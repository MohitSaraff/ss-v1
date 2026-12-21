import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/l10n/app_localizations.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainLayoutScreen extends ConsumerStatefulWidget {
  const MainLayoutScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends ConsumerState<MainLayoutScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.isDarkMode;
    final inactiveColor = isDark ? Colors.white60 : const Color(0xFF52525B);

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : Colors.white,
          border: Border(
            top: BorderSide(color: context.borderColor, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: GNav(
              rippleColor: AppTheme.primaryOrange.withValues(alpha: 0.12),
              hoverColor: AppTheme.primaryOrange.withValues(alpha: 0.06),
              gap: 7,
              activeColor: Colors.white,
              iconSize: 20.sp,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              duration: const Duration(milliseconds: 280),
              tabBackgroundColor: AppTheme.primaryOrange,
              tabBorderRadius: 24,
              color: inactiveColor,
              selectedIndex: widget.navigationShell.currentIndex,
              textStyle: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              onTabChange: (index) {
                widget.navigationShell.goBranch(
                  index,
                  initialLocation: index == widget.navigationShell.currentIndex,
                );
              },
              tabs: [
                GButton(
                  icon: LucideIcons.house,
                  text: l10n.homeLabel,
                ),
                const GButton(
                  icon: LucideIcons.compass,
                  text: 'Explore',
                ),
                GButton(
                  icon: LucideIcons.layoutGrid,
                  text: l10n.servicesLabel,
                ),
                const GButton(
                  icon: LucideIcons.user,
                  text: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
