import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class ServicesHubScreen extends StatefulWidget {
  const ServicesHubScreen({super.key});

  @override
  State<ServicesHubScreen> createState() => _ServicesHubScreenState();
}

class _ServicesHubScreenState extends State<ServicesHubScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const _allServices = [
    _ServiceItem(
      title: 'Home Loans',
      subtitle: 'Instant pre-approval & low rates',
      icon: LucideIcons.landmark,
      route: '/services/loan',
      badge: 'POPULAR',
    ),
    _ServiceItem(
      title: 'Legal & Valuation',
      subtitle: 'Title search, RERA & agreements',
      icon: LucideIcons.scale,
      route: '/services/legal',
    ),
    _ServiceItem(
      title: 'Materials Store',
      subtitle: 'Cement, steel, tiles & bricks',
      icon: LucideIcons.package,
      route: '/services/marketplace',
      badge: 'NEW',
    ),
    _ServiceItem(
      title: 'Packers & Movers',
      subtitle: 'Insured door-to-door shifting',
      icon: LucideIcons.truck,
      route: '/services/movers',
    ),
    _ServiceItem(
      title: 'Architect & Civil',
      subtitle: 'Floor plans, 3D & contractors',
      icon: LucideIcons.pencilRuler,
      route: '/services/construction',
    ),
    _ServiceItem(
      title: 'Home Insurance',
      subtitle: 'Protect property & structure',
      icon: LucideIcons.shieldCheck,
      route: '/services/insurance',
    ),
    _ServiceItem(
      title: 'Maintenance',
      subtitle: 'Plumbing, electrical & AC',
      icon: LucideIcons.wrench,
      route: '/services/maintenance',
    ),
    _ServiceItem(
      title: 'EMI Calculator',
      subtitle: 'Plan monthly home loan EMI',
      icon: LucideIcons.calculator,
      route: '/services/emi-calculator',
    ),
  ];

  static const _ecosystemList = [
    _ServiceItem(
      title: 'Interior Solutions',
      subtitle: 'Modular kitchens, wardrobes & full home interiors',
      icon: LucideIcons.sofa,
      route: '/services/construction?service=Interiors',
    ),
    _ServiceItem(
      title: 'Plumbing Services',
      subtitle: 'Leak repairs, bathroom fittings & pipeline work',
      icon: LucideIcons.droplets,
      route: '/services/other?category=Plumbing%20fitting%20%26%20service',
    ),
    _ServiceItem(
      title: 'Electrical Services',
      subtitle: 'Wiring, inverter setup & smart home switches',
      icon: LucideIcons.zap,
      route: '/services/other?category=Electrical%20fitting%20%26%20services',
    ),
    _ServiceItem(
      title: 'Track My Bookings',
      subtitle: 'Live status of loans, movers, legal & orders',
      icon: LucideIcons.mapPin,
      route: '/services/tracking',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchController.text.trim().toLowerCase();
    final filteredGrid = q.isEmpty
        ? _allServices
        : _allServices
            .where(
              (s) =>
                  s.title.toLowerCase().contains(q) ||
                  s.subtitle.toLowerCase().contains(q),
            )
            .toList();

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'Services',
            showBack: false,
            trailing: FigmaNotificationBell(
              onTap: () => context.push('/notifications'),
            ),
            bottom: FigmaSearchBar(
              hint: 'Search loans, legal, movers, materials...',
              controller: _searchController,
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Promo Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18.w),
                    decoration: BoxDecoration(
                      color: AppTheme.navyDark,
                      borderRadius: BorderRadius.circular(18.w),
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
                                      .withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(20.w),
                                ),
                                child: Text(
                                  'VERIFIED PROFESSIONALS',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 9.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryOrangeLight,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'End-to-End Property Ecosystem',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'From home loans to construction materials & shifting.',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11.5.sp,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Container(
                          width: 54.w,
                          height: 54.w,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryOrange
                                .withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            LucideIcons.sparkles,
                            color: AppTheme.primaryOrange,
                            size: 26.w,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),
                  Text(
                    'Core Services',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 1.25,
                    ),
                    itemCount: filteredGrid.length,
                    itemBuilder: (context, index) {
                      final item = filteredGrid[index];
                      return GestureDetector(
                        onTap: () => context.push(item.route),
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 40.w,
                                    height: 40.w,
                                    decoration: BoxDecoration(
                                      color: context.isDarkMode
                                          ? AppTheme.primaryOrange
                                              .withValues(alpha: 0.16)
                                          : AppTheme.softPeach,
                                      borderRadius: BorderRadius.circular(12.w),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: AppTheme.primaryOrange,
                                      size: 20.w,
                                    ),
                                  ),
                                  if (item.badge != null)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 2.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryOrange,
                                        borderRadius:
                                            BorderRadius.circular(12.w),
                                      ),
                                      child: Text(
                                        item.badge!,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 8.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w600,
                                      color: context.primaryTextColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    item.subtitle,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10.5.sp,
                                      color: context.secondaryTextColor,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 22.h),
                  Text(
                    'Home & Utility Services',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  ..._ecosystemList.map((item) {
                    return GestureDetector(
                      onTap: () => context.push(item.route),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: context.cardColor,
                          borderRadius: BorderRadius.circular(16.w),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42.w,
                              height: 42.w,
                              decoration: BoxDecoration(
                                color: context.isDarkMode
                                    ? AppTheme.primaryOrange
                                        .withValues(alpha: 0.16)
                                    : AppTheme.softPeach,
                                borderRadius: BorderRadius.circular(12.w),
                              ),
                              child: Icon(
                                item.icon,
                                color: AppTheme.primaryOrange,
                                size: 20.w,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w600,
                                      color: context.primaryTextColor,
                                    ),
                                  ),
                                  Text(
                                    item.subtitle,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11.sp,
                                      color: context.secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const FigmaChevronCircle(),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final String? badge;

  const _ServiceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    this.badge,
  });
}
