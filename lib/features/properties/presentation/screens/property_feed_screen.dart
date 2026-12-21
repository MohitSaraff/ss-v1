import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/currency_utils.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/features/properties/domain/property_model.dart';
import 'package:sampatti_bazar/features/properties/presentation/widgets/property_map_view.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class PropertyFeedScreen extends ConsumerStatefulWidget {
  const PropertyFeedScreen({super.key});

  @override
  ConsumerState<PropertyFeedScreen> createState() => _PropertyFeedScreenState();
}

class _PropertyFeedScreenState extends ConsumerState<PropertyFeedScreen> {
  bool _showMapMode = false;
  String _selectedCategory = 'All';
  String _selectedPropertyType = 'All';
  String _selectedBedrooms = 'Any';
  String _selectedSort = 'Relevance';
  bool _verifiedOnly = false;
  RangeValues _priceRange = const RangeValues(0, 500); // in Lakhs (0 to 5 Cr)
  final TextEditingController _searchController = TextEditingController();

  static const _categories = ['All', 'Buy', 'Rent', 'Plot'];
  static const _propertyTypes = [
    'All',
    'Apartment',
    'Villa',
    'Plot',
    'Commercial',
  ];
  static const _bedroomOptions = ['Any', '1 BHK', '2 BHK', '3 BHK', '4+ BHK'];
  static const _sortOptions = [
    'Relevance',
    'Price: Low to High',
    'Price: High to Low',
    'Newest First',
    'Area: Largest First',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PropertyModel> _applyFilters(List<PropertyModel> list) {
    final query = _searchController.text.trim().toLowerCase();

    var result = list.where((p) {
      if (query.isNotEmpty) {
        final match = p.title.toLowerCase().contains(query) ||
            p.location.toLowerCase().contains(query) ||
            p.city.toLowerCase().contains(query) ||
            (p.areaName?.toLowerCase().contains(query) ?? false);
        if (!match) return false;
      }

      if (_selectedCategory == 'Buy') {
        final t = p.type.toLowerCase();
        if (!t.contains('sell') && !t.contains('sale') && t != 'buy') {
          return false;
        }
      } else if (_selectedCategory == 'Rent') {
        final t = p.type.toLowerCase();
        if (!t.contains('rent') && !t.contains('lease') && t != 'pg') {
          return false;
        }
      } else if (_selectedCategory == 'Plot') {
        final pt = p.propertyType.toLowerCase();
        if (!pt.contains('plot') && !pt.contains('land')) return false;
      }

      if (_selectedPropertyType != 'All' &&
          !p.propertyType
              .toLowerCase()
              .contains(_selectedPropertyType.toLowerCase())) {
        return false;
      }

      if (_selectedBedrooms != 'Any') {
        final minBhk = int.tryParse(_selectedBedrooms[0]) ?? 0;
        if (_selectedBedrooms.contains('+')) {
          if (p.bedrooms < minBhk) return false;
        } else {
          if (p.bedrooms != minBhk) return false;
        }
      }

      if (_verifiedOnly && !p.isVerified) return false;

      final priceInLakhs = (p.activeDiscountedPrice ?? p.price) / 100000.0;
      if (_priceRange.end < 500 && priceInLakhs > _priceRange.end) return false;
      if (_priceRange.start > 0 && priceInLakhs < _priceRange.start) {
        return false;
      }

      return true;
    }).toList();

    switch (_selectedSort) {
      case 'Price: Low to High':
        result.sort((a, b) => (a.activeDiscountedPrice ?? a.price)
            .compareTo(b.activeDiscountedPrice ?? b.price));
        break;
      case 'Price: High to Low':
        result.sort((a, b) => (b.activeDiscountedPrice ?? b.price)
            .compareTo(a.activeDiscountedPrice ?? a.price));
        break;
      case 'Newest First':
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'Area: Largest First':
        result.sort((a, b) => b.areaSqFt.compareTo(a.areaSqFt));
        break;
    }

    return result;
  }

  void _showFilterSheet() {
    String tempType = _selectedPropertyType;
    String tempBhk = _selectedBedrooms;
    RangeValues tempPrice = _priceRange;
    bool tempVerified = _verifiedOnly;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: ctx.borderColor,
                    borderRadius: BorderRadius.circular(10.w),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Properties',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: ctx.primaryTextColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: Icon(LucideIcons.x, size: 20.w),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'Property Type',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: ctx.primaryTextColor,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: _propertyTypes.map((type) {
                  final active = tempType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: active,
                    selectedColor: AppTheme.primaryOrange,
                    backgroundColor: AppTheme.surfaceLight,
                    labelStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: active ? Colors.white : ctx.primaryTextColor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.w),
                      side: BorderSide(
                        color:
                            active ? AppTheme.primaryOrange : ctx.borderColor,
                      ),
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setSheetState(() => tempType = type),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.h),
              Text(
                'BHK Type',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: ctx.primaryTextColor,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: _bedroomOptions.map((bhk) {
                  final active = tempBhk == bhk;
                  return ChoiceChip(
                    label: Text(bhk),
                    selected: active,
                    selectedColor: AppTheme.primaryOrange,
                    backgroundColor: AppTheme.surfaceLight,
                    labelStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: active ? Colors.white : ctx.primaryTextColor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.w),
                      side: BorderSide(
                        color:
                            active ? AppTheme.primaryOrange : ctx.borderColor,
                      ),
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setSheetState(() => tempBhk = bhk),
                  );
                }).toList(),
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Budget Range',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: ctx.primaryTextColor,
                    ),
                  ),
                  Text(
                    '₹${tempPrice.start.toInt()}L - ${tempPrice.end >= 500 ? '₹5Cr+' : '₹${tempPrice.end.toInt()}L'}',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                ],
              ),
              RangeSlider(
                values: tempPrice,
                min: 0,
                max: 500,
                divisions: 50,
                onChanged: (v) => setSheetState(() => tempPrice = v),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Verified Properties Only',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: ctx.primaryTextColor,
                    ),
                  ),
                  Switch(
                    value: tempVerified,
                    onChanged: (v) => setSheetState(() => tempVerified = v),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _selectedPropertyType = 'All';
                          _selectedBedrooms = 'Any';
                          _priceRange = const RangeValues(0, 500);
                          _verifiedOnly = false;
                        });
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedPropertyType = tempType;
                          _selectedBedrooms = tempBhk;
                          _priceRange = tempPrice;
                          _verifiedOnly = tempVerified;
                        });
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: ctx.borderColor,
                  borderRadius: BorderRadius.circular(10.w),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              'Sort By',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: ctx.primaryTextColor,
              ),
            ),
            SizedBox(height: 10.h),
            ..._sortOptions.map((opt) {
              final selected = _selectedSort == opt;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  opt,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14.sp,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? AppTheme.primaryOrange
                        : ctx.primaryTextColor,
                  ),
                ),
                trailing: Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected
                      ? AppTheme.primaryOrange
                      : ctx.secondaryTextColor,
                ),
                onTap: () {
                  setState(() => _selectedSort = opt);
                  Navigator.of(ctx).pop();
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final propertiesAsync = ref.watch(propertiesStreamProvider);
    final user = ref.watch(currentUserDataProvider).value;
    final savedIds = user != null
        ? (ref.watch(savedPropertiesProvider(user.uid)).value ?? [])
            .map((e) => e.id)
            .toSet()
        : <String>{};

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'Explore',
            showBack: GoRouter.of(context).canPop(),
            trailing: GestureDetector(
              onTap: () => setState(() => _showMapMode = !_showMapMode),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: _showMapMode
                      ? AppTheme.primaryOrange
                      : context.cardColor,
                  borderRadius: BorderRadius.circular(20.w),
                  border: Border.all(
                    color: _showMapMode
                        ? AppTheme.primaryOrange
                        : context.borderColor,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showMapMode ? LucideIcons.layoutGrid : LucideIcons.map,
                      size: 15.w,
                      color: _showMapMode
                          ? Colors.white
                          : AppTheme.primaryOrange,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      _showMapMode ? 'Grid' : 'Map',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: _showMapMode
                            ? Colors.white
                            : context.primaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottom: Column(
              children: [
                FigmaSearchBar(
                  hint: 'Search locality, project, or BHK',
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  onFilterTap: _showFilterSheet,
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  height: 34.h,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ..._categories.map((cat) {
                        final active = _selectedCategory == cat;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Container(
                            margin: EdgeInsets.only(right: 8.w),
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppTheme.primaryOrange
                                  : context.cardColor,
                              borderRadius: BorderRadius.circular(20.w),
                              border: Border.all(
                                color: active
                                    ? AppTheme.primaryOrange
                                    : context.borderColor,
                              ),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? Colors.white
                                    : context.primaryTextColor,
                              ),
                            ),
                          ),
                        );
                      }),
                      GestureDetector(
                        onTap: _showSortSheet,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: context.cardColor,
                            borderRadius: BorderRadius.circular(20.w),
                            border: Border.all(color: context.borderColor),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.arrowUpDown,
                                size: 13.w,
                                color: AppTheme.primaryOrange,
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                'Sort',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: context.primaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: propertiesAsync.when(
              data: (allProps) {
                final filtered = _applyFilters(allProps);
                if (_showMapMode) {
                  return PropertyMapView(properties: filtered);
                }
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.searchX,
                          size: 44.w,
                          color: AppTheme.primaryOrange.withValues(alpha: 0.4),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'No matching properties found',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: context.primaryTextColor,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        TextButton(
                          onPressed: () => setState(() {
                            _selectedCategory = 'All';
                            _selectedPropertyType = 'All';
                            _selectedBedrooms = 'Any';
                            _verifiedOnly = false;
                            _priceRange = const RangeValues(0, 500);
                            _searchController.clear();
                          }),
                          child: const Text(
                            'Clear Filters',
                            style: TextStyle(color: AppTheme.primaryOrange),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  color: AppTheme.primaryOrange,
                  onRefresh: () async {
                    ref.invalidate(propertiesStreamProvider);
                    await ref.read(propertiesStreamProvider.future);
                  },
                  child: GridView.builder(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final prop = filtered[index];
                      return FigmaPropertyCard(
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
                  ),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryOrange),
              ),
              error: (e, _) => Center(
                child: Text(
                  'Failed to load properties',
                  style: TextStyle(color: context.secondaryTextColor),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
