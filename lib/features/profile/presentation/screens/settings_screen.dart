import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/providers/locale_provider.dart';
import 'package:sampatti_bazar/core/providers/theme_provider.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/l10n/app_localizations.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class AppSettingsScreen extends ConsumerStatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  ConsumerState<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends ConsumerState<AppSettingsScreen> {
  bool _pushNotifications = true;
  bool _emailUpdates = false;
  bool _locationServices = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: l10n.settings,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel(context, l10n.appearance),
                  _sectionCard(context, [
                    _tile(
                      context,
                      icon: LucideIcons.moon,
                      title: l10n.darkMode,
                      trailing: Switch(
                        value: isDark,
                        onChanged: (_) =>
                            ref.read(themeProvider.notifier).toggleTheme(),
                      ),
                    ),
                    _divider(context),
                    _tile(
                      context,
                      icon: LucideIcons.globe,
                      title: l10n.language,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            locale.languageCode == 'en'
                                ? l10n.english
                                : l10n.hindi,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          const FigmaChevronCircle(),
                        ],
                      ),
                      onTap: () =>
                          ref.read(localeProvider.notifier).toggleLocale(),
                    ),
                  ]),

                  SizedBox(height: 20.h),
                  _sectionLabel(context, l10n.notifications),
                  _sectionCard(context, [
                    _tile(
                      context,
                      icon: LucideIcons.bell,
                      title: l10n.pushNotifications,
                      trailing: Switch(
                        value: _pushNotifications,
                        onChanged: (v) =>
                            setState(() => _pushNotifications = v),
                      ),
                    ),
                    _divider(context),
                    _tile(
                      context,
                      icon: LucideIcons.mail,
                      title: l10n.emailUpdates,
                      trailing: Switch(
                        value: _emailUpdates,
                        onChanged: (v) => setState(() => _emailUpdates = v),
                      ),
                    ),
                    _divider(context),
                    _tile(
                      context,
                      icon: LucideIcons.mapPin,
                      title: l10n.locationServices,
                      trailing: Switch(
                        value: _locationServices,
                        onChanged: (v) => setState(() => _locationServices = v),
                      ),
                    ),
                  ]),

                  SizedBox(height: 20.h),
                  _sectionLabel(context, 'Account'),
                  _sectionCard(context, [
                    _tile(
                      context,
                      icon: LucideIcons.logOut,
                      title: 'Log Out',
                      trailing: const FigmaChevronCircle(),
                      onTap: () => showFigmaConfirmDialog(
                        context,
                        icon: LucideIcons.logOut,
                        title: 'Log Out?',
                        subtitle:
                            'You can sign back in anytime using your mobile number.',
                        confirmText: 'Log Out',
                        onConfirm: () async {
                          await ref.read(userRepositoryProvider).clearCache();
                          await ref.read(authRepositoryProvider).signOut();
                          if (context.mounted) context.go('/login');
                        },
                      ),
                    ),
                    _divider(context),
                    _tile(
                      context,
                      icon: LucideIcons.trash2,
                      title: 'Delete Account',
                      titleColor: const Color(0xFFEF4444),
                      iconColor: const Color(0xFFEF4444),
                      trailing: const FigmaChevronCircle(),
                      onTap: () => showFigmaConfirmDialog(
                        context,
                        icon: LucideIcons.trash2,
                        title: 'Delete Account?',
                        subtitle:
                            'This will permanently remove your saved properties and account data.',
                        confirmText: 'Delete',
                        onConfirm: () async {
                          final currentUser = FirebaseAuth.instance.currentUser;
                          if (currentUser == null) return;
                          try {
                            await currentUser.delete();
                            await ref.read(userRepositoryProvider).clearCache();
                            if (context.mounted) context.go('/login');
                          } on FirebaseAuthException catch (e) {
                            if (!context.mounted) return;
                            final msg = e.code == 'requires-recent-login'
                                ? 'Please sign in again before deleting your account.'
                                : (e.message ?? 'Could not delete account.');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(msg)),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not delete account: $e')),
                            );
                          }
                        },
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: context.secondaryTextColor,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _sectionCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(children: children),
    );
  }

  Widget _divider(BuildContext context) =>
      Divider(height: 1, indent: 56.w, color: context.borderColor);

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
    Color? titleColor,
    Color? iconColor,
  }) {
    final c = iconColor ?? AppTheme.primaryOrange;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10.w),
        ),
        child: Icon(icon, color: c, size: 18.w),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13.5.sp,
          fontWeight: FontWeight.w600,
          color: titleColor ?? context.primaryTextColor,
        ),
      ),
      trailing: trailing,
    );
  }
}
