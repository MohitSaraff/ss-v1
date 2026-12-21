import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserDataProvider);
    final user = userAsync.value;
    final name = user?.name?.isNotEmpty == true ? user!.name! : 'Sampatti User';
    final contact = user != null && user.phoneNumber.isNotEmpty
        ? user.phoneNumber
        : (user?.email ?? 'Tap edit to complete profile');

    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'My Profile',
            showBack: GoRouter.of(context).canPop(),
            trailing: FigmaNotificationBell(
              onTap: () => context.push('/notifications'),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
              child: Column(
                children: [
                  // User Identity Card
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(18.w),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.5.w),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.primaryOrange,
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 30.w,
                            backgroundColor: AppTheme.softPeach,
                            backgroundImage: user?.profileImageUrl != null
                                ? CachedNetworkImageProvider(
                                    user!.profileImageUrl!,
                                  )
                                : null,
                            child: user?.profileImageUrl == null
                                ? Text(
                                    name.substring(0, 1).toUpperCase(),
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 22.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryOrange,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: context.primaryTextColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                contact,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12.sp,
                                  color: context.secondaryTextColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.verifiedGreenBg,
                                  borderRadius: BorderRadius.circular(12.w),
                                ),
                                child: Text(
                                  'Verified Member',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.verifiedGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/profile/edit'),
                          child: Container(
                            width: 36.w,
                            height: 36.w,
                            decoration: const BoxDecoration(
                              color: AppTheme.softPeach,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.pencil,
                              size: 16.w,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Quick Action Shortcuts
                  Row(
                    children: [
                      _QuickStatCard(
                        icon: LucideIcons.heart,
                        label: 'Saved',
                        onTap: () => context.push('/saved'),
                      ),
                      SizedBox(width: 10.w),
                      _QuickStatCard(
                        icon: LucideIcons.building2,
                        label: 'My Listings',
                        onTap: () => context.push('/properties/my'),
                      ),
                      SizedBox(width: 10.w),
                      _QuickStatCard(
                        icon: LucideIcons.messageSquare,
                        label: 'Messages',
                        onTap: () => context.push('/chats'),
                      ),
                    ],
                  ),

                  SizedBox(height: 18.h),

                  // Menu Group 1: Activity
                  Container(
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(18.w),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Column(
                      children: [
                        _ProfileMenuTile(
                          icon: LucideIcons.circlePlus,
                          title: 'Post a Property',
                          subtitle: 'List free with 0% brokerage',
                          onTap: () => context.push('/add-property'),
                        ),
                        _divider(context),
                        _ProfileMenuTile(
                          icon: LucideIcons.calendarCheck,
                          title: 'Visit Requests & Bookings',
                          subtitle: 'Track site visits and service orders',
                          onTap: () => context.push('/services/tracking'),
                        ),
                        _divider(context),
                        _ProfileMenuTile(
                          icon: LucideIcons.fileText,
                          title: 'My Documents',
                          subtitle: 'Agreements, KYC & property papers',
                          onTap: () => context.push('/profile/documents'),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 14.h),

                  // Menu Group 2: Preferences & Support
                  Container(
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(18.w),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Column(
                      children: [
                        _ProfileMenuTile(
                          icon: LucideIcons.settings,
                          title: 'Settings',
                          subtitle: 'Notifications, dark mode & language',
                          onTap: () => context.push('/profile/settings'),
                        ),
                        _divider(context),
                        _ProfileMenuTile(
                          icon: LucideIcons.lifeBuoy,
                          title: 'Help & Support',
                          subtitle: 'FAQs, live chat & customer care',
                          onTap: () => context.push('/profile/support'),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showFigmaConfirmDialog(
                          context,
                          icon: LucideIcons.logOut,
                          title: 'Log Out?',
                          subtitle:
                              'Are you sure you want to log out of your Sampattibazar account?',
                          confirmText: 'Log Out',
                          onConfirm: () async {
                            await ref.read(userRepositoryProvider).clearCache();
                            await ref.read(authRepositoryProvider).signOut();
                            if (context.mounted) context.go('/login');
                          },
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEF4444),
                        side: BorderSide(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                        ),
                      ),
                      icon: Icon(LucideIcons.logOut, size: 18.w),
                      label: const Text('Log Out'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) =>
      Divider(height: 1, indent: 60.w, color: context.borderColor);
}

class _QuickStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickStatCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(16.w),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppTheme.primaryOrange.withValues(alpha: 0.16)
                      : AppTheme.softPeach,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppTheme.primaryOrange, size: 18.w),
              ),
              SizedBox(height: 8.h),
              Text(
                label,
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
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.w),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? AppTheme.primaryOrange.withValues(alpha: 0.16)
                    : AppTheme.softPeach,
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Icon(icon, color: AppTheme.primaryOrange, size: 18.w),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                      color: context.primaryTextColor,
                    ),
                  ),
                  Text(
                    subtitle,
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
  }
}
