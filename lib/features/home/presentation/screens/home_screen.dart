import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/core/utils/currency_utils.dart';
import 'package:sampatti_bazar/core/services/location_provider.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/features/properties/domain/property_model.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedTab = 'Buy';
  static const _tabs = ['Buy', 'Rent', 'Plot'];

  List<PropertyModel> _filterByTab(List<PropertyModel> all) {
    final filtered = all.where((p) {
      final type = p.type.toLowerCase();
      final propType = p.propertyType.toLowerCase();
      if (_selectedTab == 'Buy') {
        return type.contains('sell') || type.contains('sale') || type == 'buy';
      } else if (_selectedTab == 'Rent') {
        return type.contains('rent') || type.contains('lease') || type == 'pg';
      } else {
        return propType.contains('plot') || propType.contains('land');
      }
    }).toList();
    return filtered.isNotEmpty ? filtered : all;
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserDataProvider);
    final propertiesAsync = ref.watch(propertiesStreamProvider);
    final locationAsync = ref.watch(userLocationProvider);
    final user = userAsync.value;
    final savedIds = user != null
        ? (ref.watch(savedPropertiesProvider(user.uid)).value ?? [])
            .map((e) => e.id)
            .toSet()
        : <String>{};

    final currentLocation = locationAsync.when(
      data: (city) => city,
      loading: () => 'Locating...',
      error: (_, _) => 'Jabalpur, MP',
    );

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: CustomScrollView(
        slivers: [
          // Warm Peach Top Header + Search + Category Tabs
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: context.isDarkMode
                      ? [AppTheme.cardDark, AppTheme.surfaceDark]
                      : [const Color(0xFFFFEFE4), AppTheme.surfaceLight],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Location Row + Notification Bell
                      Row(
                        children: [
                          Container(
                            width: 38.w,
                            height: 38.w,
                            decoration: const BoxDecoration(
                              color: AppTheme.softPeach,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.mapPin,
                              color: AppTheme.primaryOrange,
                              size: 18.w,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Current Location',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11.sp,
                                    color: context.secondaryTextColor,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        currentLocation,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 14.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: context.primaryTextColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(
                                      LucideIcons.chevronDown,
                                      size: 15.w,
                                      color: AppTheme.primaryOrange,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push('/saved'),
                            child: Container(
                              width: 40.w,
                              height: 40.w,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                color: context.cardColor,
                                shape: BoxShape.circle,
                                border: Border.all(color: context.borderColor),
                              ),
                              child: Icon(
                                LucideIcons.heart,
                                size: 18.w,
                                color: context.primaryTextColor,
                              ),
                            ),
                          ),
                          FigmaNotificationBell(
                            onTap: () => context.push('/notifications'),
                          ),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      // Search Bar
                      FigmaSearchBar(
                        hint: 'Search locality, project, or landmark',
                        readOnly: true,
                        onTap: () => context.go('/explore'),
                        onFilterTap: () => context.go('/explore'),
                      ),

                      SizedBox(height: 14.h),

                      // Buy / Rent / Plot Pills
                      Row(
                        children: _tabs.map((tab) {
                          final active = _selectedTab == tab;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedTab = tab),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: EdgeInsets.only(
                                  right: tab == _tabs.last ? 0 : 10.w,
                                ),
                                height: 38.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppTheme.primaryOrange
                                      : context.cardColor,
                                  borderRadius: BorderRadius.circular(24.w),
                                  border: Border.all(
                                    color: active
                                        ? AppTheme.primaryOrange
                                        : context.borderColor,
                                  ),
                                ),
                                child: Text(
                                  tab,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: active
                                        ? Colors.white
                                        : context.primaryTextColor,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ZERO BROKERAGE Navy Hero Banner
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 18.h),
              child: Container(
                padding: EdgeInsets.all(18.w),
                decoration: BoxDecoration(
                  color: AppTheme.navyDark,
                  borderRadius: BorderRadius.circular(20.w),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.navyDark.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20.w),
                            ),
                            child: Text(
                              '100% VERIFIED OWNERS',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryOrangeLight,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'ZERO BROKERAGE',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Connect directly with property owners and save up to ₹2 Lakhs.',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.5.sp,
                              color: Colors.white70,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          SizedBox(
                            height: 36.h,
                            child: ElevatedButton(
                              onPressed: () => context.go('/explore'),
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                textStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: const Text('Explore Properties'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Container(
                      width: 72.w,
                      height: 72.w,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrange.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.shieldCheck,
                        color: AppTheme.primaryOrange,
                        size: 36.w,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Near by You Section
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Near by You',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/explore'),
                    child: Text(
                      'View All',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 232.h,
              child: propertiesAsync.when(
                data: (allProps) {
                  final list = _filterByTab(allProps);
                  if (list.isEmpty) {
                    return Center(
                      child: Text(
                        'No properties available yet',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: context.secondaryTextColor,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                    scrollDirection: Axis.horizontal,
                    itemCount: list.length > 8 ? 8 : list.length,
                    separatorBuilder: (_, _) => SizedBox(width: 12.w),
                    itemBuilder: (context, index) {
                      final prop = list[index];
                      return FigmaPropertyCard(
                        width: 196.w,
                        imageUrl: prop.imageUrls.isNotEmpty
                            ? prop.imageUrls.first
                            : '',
                        priceLabel: CurrencyUtils.formatPrice(
                          prop.activeDiscountedPrice ?? prop.price,
                        ),
                        location: prop.areaName?.isNotEmpty == true
                            ? '${prop.areaName}, ${prop.city}'
                            : prop.location,
                        bhkLabel: prop.bedrooms > 0
                            ? '${prop.bedrooms} BHK'
                            : prop.propertyType,
                        areaLabel: '${prop.areaSqFt.toInt()} sq.ft.',
                        isVerified: prop.isVerified || prop.isZeroBrokerage,
                        isSaved: savedIds.contains(prop.id),
                        onTap: () =>
                            context.push('/properties/detail/${prop.id}'),
                        onSaveTap: user == null
                            ? null
                            : () => ref
                                .read(propertyRepositoryProvider)
                                .toggleSaveProperty(user.uid, prop.id),
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryOrange,
                  ),
                ),
                error: (e, _) => Center(
                  child: Text(
                    'Unable to load properties',
                    style: TextStyle(color: context.secondaryTextColor),
                  ),
                ),
              ),
            ),
          ),

          // Services 2x2 Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Services',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/services'),
                    child: Text(
                      'View All',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12.h,
              crossAxisSpacing: 12.w,
              childAspectRatio: 1.55,
              children: [
                _ServiceTile(
                  icon: LucideIcons.landmark,
                  title: 'Home Loans',
                  subtitle: 'Low interest rates',
                  onTap: () => context.push('/services/loan'),
                ),
                _ServiceTile(
                  icon: LucideIcons.scale,
                  title: 'Legal & Valuation',
                  subtitle: 'Title & RERA check',
                  onTap: () => context.push('/services/legal'),
                ),
                _ServiceTile(
                  icon: LucideIcons.truck,
                  title: 'Packers & Movers',
                  subtitle: 'Safe home shifting',
                  onTap: () => context.push('/services/movers'),
                ),
                _ServiceTile(
                  icon: LucideIcons.package,
                  title: 'Materials Store',
                  subtitle: 'Cement, steel & more',
                  onTap: () => context.push('/services/marketplace'),
                ),
              ],
            ),
          ),

          // Post Your Property CTA Card
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 24.h),
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppTheme.cardDark
                      : AppTheme.softPeach,
                  borderRadius: BorderRadius.circular(18.w),
                  border: Border.all(
                    color: AppTheme.primaryOrange.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46.w,
                      height: 46.w,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryOrange,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.plus,
                        color: Colors.white,
                        size: 22.w,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sell or Rent Faster',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              color: context.primaryTextColor,
                            ),
                          ),
                          Text(
                            'List your property free with 0% brokerage',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.5.sp,
                              color: context.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    SizedBox(
                      height: 36.h,
                      child: ElevatedButton(
                        onPressed: () => context.push('/add-property'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          textStyle: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Post Free'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16.w),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? AppTheme.primaryOrange.withValues(alpha: 0.16)
                    : AppTheme.softPeach,
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Icon(icon, color: AppTheme.primaryOrange, size: 18.w),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: context.primaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10.5.sp,
                    color: context.secondaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
