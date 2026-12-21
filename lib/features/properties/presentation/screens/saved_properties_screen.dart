import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/currency_utils.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/core/services/logger_service.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/features/properties/data/property_repository.dart';
import 'package:sampatti_bazar/l10n/app_localizations.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class SavedPropertiesScreen extends ConsumerWidget {
  const SavedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    LoggerService.trackScreen('SavedPropertiesScreen');
    final userAsync = ref.watch(currentUserDataProvider);
    final l10n = AppLocalizations.of(context)!;

    return userAsync.when(
      data: (user) {
        if (user == null) {
          return Scaffold(
            backgroundColor: context.scaffoldColor,
            body: Column(
              children: [
                FigmaWarmHeader(title: l10n.savedProperties),
                Expanded(
                  child: Center(child: Text(l10n.pleaseLoginToSeeSaved)),
                ),
              ],
            ),
          );
        }

        final savedAsync = ref.watch(savedPropertiesProvider(user.uid));

        return Scaffold(
          backgroundColor: context.scaffoldColor,
          body: Column(
            children: [
              FigmaWarmHeader(
                title: l10n.savedProperties,
                onBack: () => context.pop(),
              ),
              Expanded(
                child: savedAsync.when(
                  data: (properties) {
                    if (properties.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 72.w,
                              height: 72.w,
                              decoration: const BoxDecoration(
                                color: AppTheme.softPeach,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                LucideIcons.heart,
                                size: 32.w,
                                color: AppTheme.primaryOrange,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              l10n.noSavedYet,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: context.primaryTextColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 15.sp,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'Tap the heart icon on any property to save it here.',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: context.secondaryTextColor,
                                fontSize: 12.5.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            ElevatedButton(
                              onPressed: () => context.go('/explore'),
                              child: const Text('Explore Properties'),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: AppTheme.primaryOrange,
                      onRefresh: () async {
                        ref.invalidate(savedPropertiesProvider(user.uid));
                        await ref.read(savedPropertiesProvider(user.uid).future);
                      },
                      child: GridView.builder(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: properties.length,
                        itemBuilder: (context, index) {
                          final prop = properties[index];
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
                            isSaved: true,
                            onTap: () =>
                                context.push('/properties/detail/${prop.id}'),
                            onSaveTap: () => ref
                                .read(propertyRepositoryProvider)
                                .toggleSaveProperty(user.uid, prop.id),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                  error: (e, st) {
                    LoggerService.e(
                      'Error loading saved properties',
                      error: e,
                      stack: st,
                    );
                    return Center(child: Text('Error: $e'));
                  },
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryOrange),
        ),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
