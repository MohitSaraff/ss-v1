import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class WelcomeWalkthroughScreen extends StatefulWidget {
  const WelcomeWalkthroughScreen({super.key});

  @override
  State<WelcomeWalkthroughScreen> createState() =>
      _WelcomeWalkthroughScreenState();
}

class _WelcomeWalkthroughScreenState extends State<WelcomeWalkthroughScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _slides = [
    _WalkthroughSlideData(
      badge: '0% BROKERAGE',
      title: 'Zero Brokerage.\nDirect Owners.',
      subtitle:
          'Buy, sell, or rent verified properties directly with owners — no middlemen, no hidden commission.',
      icon: LucideIcons.house,
      secondaryIcons: [
        (LucideIcons.badgeCheck, 'Verified'),
        (LucideIcons.indianRupee, '0% Fee'),
        (LucideIcons.shieldCheck, 'Direct'),
      ],
    ),
    _WalkthroughSlideData(
      badge: '100% VERIFIED',
      title: 'Every Property\nChecked & Verified',
      subtitle:
          'Explore RERA-registered apartments, independent villas, and plots with transparent legal documents.',
      icon: LucideIcons.shieldCheck,
      secondaryIcons: [
        (LucideIcons.fileCheck, 'Title Check'),
        (LucideIcons.mapPin, 'Site Visit'),
        (LucideIcons.sparkles, 'Best Value'),
      ],
    ),
    _WalkthroughSlideData(
      badge: 'ALL-IN-ONE ECOSYSTEM',
      title: 'Loans, Legal, Movers\n& Materials in One App',
      subtitle:
          'Book architects, packers & movers, home loans, legal valuation, and construction materials effortlessly.',
      icon: LucideIcons.layoutGrid,
      secondaryIcons: [
        (LucideIcons.landmark, 'Home Loan'),
        (LucideIcons.scale, 'Legal'),
        (LucideIcons.truck, 'Movers'),
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFEFE4),
              AppTheme.surfaceLight,
              AppTheme.surfaceLight,
            ],
            stops: [0.0, 0.35, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Logo + Skip
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 8.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SampattiLogo(fontSize: 20, showTagline: false),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Slides
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Illustration Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(28.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28.w),
                              border: Border.all(color: AppTheme.borderLight),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryOrange
                                      .withValues(alpha: 0.08),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.softPeach,
                                    borderRadius: BorderRadius.circular(20.w),
                                  ),
                                  child: Text(
                                    slide.badge,
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryOrange,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 22.h),
                                Container(
                                  width: 96.w,
                                  height: 96.w,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppTheme.primaryOrange,
                                        AppTheme.primaryOrangeLight,
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primaryOrange
                                            .withValues(alpha: 0.3),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    slide.icon,
                                    color: Colors.white,
                                    size: 44.w,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: slide.secondaryIcons.map((item) {
                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                        vertical: 8.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceLight,
                                        borderRadius:
                                            BorderRadius.circular(14.w),
                                        border: Border.all(
                                          color: AppTheme.borderLight,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            item.$1,
                                            size: 13.w,
                                            color: AppTheme.primaryOrange,
                                          ),
                                          SizedBox(width: 5.w),
                                          Text(
                                            item.$2,
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 10.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.navyDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 32.h),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navyDark,
                              height: 1.25,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.5.sp,
                              color: AppTheme.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Dots + CTA
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 28.h),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          width: active ? 26.w : 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            color: active
                                ? AppTheme.primaryOrange
                                : AppTheme.primaryOrange.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10.w),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 24.h),
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed: _onNext,
                        child: Text(
                          _currentPage == _slides.length - 1
                              ? 'Get Started'
                              : 'Next',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalkthroughSlideData {
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<(IconData, String)> secondaryIcons;

  const _WalkthroughSlideData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.secondaryIcons,
  });
}
