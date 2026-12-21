import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/core/widgets/contact_bottom_sheet.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      'How do I list a property with zero brokerage?',
      'Tap "Post Free" on the Home screen or "Post a Property" in your Profile, add basic details, photos, and pricing, and submit for instant verification.'
    ),
    (
      'How does Sampattibazar verify listings?',
      'Our field and legal teams check ownership documents, RERA registration, and property photos before adding the green Verified badge.'
    ),
    (
      'How do I schedule a site visit?',
      'Open any property detail page and tap "Schedule Visit" to pick a convenient date and time slot directly with the owner.'
    ),
    (
      'How can I track my loan or movers booking?',
      'Go to Services > Track My Bookings or Profile > Visit Requests & Bookings to see live status updates.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldColor,
      body: Column(
        children: [
          FigmaWarmHeader(
            title: 'Help & Support',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Support Hero Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18.w),
                    decoration: BoxDecoration(
                      color: AppTheme.navyDark,
                      borderRadius: BorderRadius.circular(18.w),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How can we help you today?',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'Our support team responds in under 2 minutes.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12.sp,
                            color: Colors.white70,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        SizedBox(
                          height: 40.h,
                          child: ElevatedButton.icon(
                            onPressed: () => ContactBottomSheet.show(context),
                            icon: Icon(LucideIcons.messageCircle, size: 16.w),
                            label: const Text('Start Live Chat'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 22.h),
                  Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  ..._faqs.map((faq) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(14.w),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Theme(
                        data: Theme.of(context)
                            .copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          iconColor: AppTheme.primaryOrange,
                          collapsedIconColor: AppTheme.primaryOrange,
                          tilePadding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 2.h,
                          ),
                          childrenPadding:
                              EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
                          title: Text(
                            faq.$1,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: context.primaryTextColor,
                            ),
                          ),
                          children: [
                            Text(
                              faq.$2,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12.sp,
                                color: context.secondaryTextColor,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  SizedBox(height: 18.h),
                  Text(
                    'Contact Channels',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  _contactTile(
                    context,
                    icon: LucideIcons.headphones,
                    title: 'Live Chat Support',
                    subtitle: 'Average response: < 2 mins',
                    onTap: () => ContactBottomSheet.show(context),
                  ),
                  _contactTile(
                    context,
                    icon: LucideIcons.mail,
                    title: 'Email Support',
                    subtitle: 'support@sampattibazar.com',
                    onTap: () => ContactBottomSheet.show(context),
                  ),
                  _contactTile(
                    context,
                    icon: LucideIcons.phoneCall,
                    title: 'Toll-Free Helpline',
                    subtitle: '+91 1800-419-5555',
                    onTap: () => ContactBottomSheet.show(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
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
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? AppTheme.primaryOrange.withValues(alpha: 0.16)
                    : AppTheme.softPeach,
                borderRadius: BorderRadius.circular(12.w),
              ),
              child: Icon(icon, color: AppTheme.primaryOrange, size: 19.w),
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
                      fontSize: 11.5.sp,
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
