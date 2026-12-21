import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';

/// Exact Figma Sampattibazar wordmark logo with house roofline over "bazar"
class SampattiLogo extends StatelessWidget {
  final double fontSize;
  final bool showTagline;

  const SampattiLogo({
    super.key,
    this.fontSize = 30,
    this.showTagline = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              right: 2,
              top: -fontSize * 0.42,
              child: CustomPaint(
                size: Size(fontSize * 2.5, fontSize * 0.55),
                painter: _RooflinePainter(),
              ),
            ),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: fontSize.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  height: 1.1,
                ),
                children: const [
                  TextSpan(
                    text: 'Sampatti',
                    style: TextStyle(color: AppTheme.navyDark),
                  ),
                  TextSpan(
                    text: 'bazar',
                    style: TextStyle(color: AppTheme.primaryOrange),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (showTagline) ...[
          SizedBox(height: 6.h),
          Text(
            'Zero Brokerage. 100% Trust.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: (fontSize * 0.34).sp,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ],
    );
  }
}

class _RooflinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.52, 2)
      ..lineTo(size.width, size.height);
    canvas.drawPath(path, paint);

    // Small chimney accent
    final chimney = Paint()
      ..color = AppTheme.primaryOrange
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.72, size.height * 0.16, 4.5, size.height * 0.34),
        const Radius.circular(1.5),
      ),
      chimney,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Signature soft warm peach wave header used across Figma screens
class FigmaWarmHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? bottom;
  final bool showBack;

  const FigmaWarmHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.bottom,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppTheme.cardDark, AppTheme.surfaceDark]
              : [const Color(0xFFFFEFE4), AppTheme.surfaceLight],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showBack) ...[
                    GestureDetector(
                      onTap: onBack ?? () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 36.w,
                        height: 36.w,
                        alignment: Alignment.center,
                        child: Icon(
                          LucideIcons.chevronLeft,
                          size: 22.w,
                          color: context.primaryTextColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: context.primaryTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ?trailing,
                ],
              ),
              if (bottom != null) ...[
                SizedBox(height: 12.h),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular orange notification bell button from Figma Home / Explore / Services
class FigmaNotificationBell extends StatelessWidget {
  final VoidCallback onTap;
  final bool hasUnread;

  const FigmaNotificationBell({
    super.key,
    required this.onTap,
    this.hasUnread = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: const BoxDecoration(
          color: AppTheme.primaryOrange,
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(LucideIcons.bell, color: Colors.white, size: 20.w),
            if (hasUnread)
              Positioned(
                top: 9.w,
                right: 10.w,
                child: Container(
                  width: 7.w,
                  height: 7.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFACC15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primaryOrange, width: 1.2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pill search bar with optional orange filter button matching Figma
class FigmaSearchBar extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final bool readOnly;

  const FigmaSearchBar({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onTap,
    this.onFilterTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: context.isDarkMode ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(28.w),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 14.w),
          Icon(
            LucideIcons.search,
            size: 18.w,
            color: context.secondaryTextColor,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              onTap: onTap,
              onChanged: onChanged,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13.sp,
                color: context.primaryTextColor,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.sp,
                  color: context.secondaryTextColor.withValues(alpha: 0.75),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (onFilterTap != null) ...[
            GestureDetector(
              onTap: onFilterTap,
              child: Container(
                margin: EdgeInsets.only(right: 6.w),
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: AppTheme.softPeach,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.slidersHorizontal,
                  size: 16.w,
                  color: AppTheme.primaryOrange,
                ),
              ),
            ),
          ] else
            SizedBox(width: 14.w),
        ],
      ),
    );
  }
}

/// Soft peach circular chevron button used in Profile / Services / Help lists
class FigmaChevronCircle extends StatelessWidget {
  const FigmaChevronCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.w,
      height: 28.w,
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppTheme.primaryOrange.withValues(alpha: 0.16)
            : AppTheme.softPeach,
        shape: BoxShape.circle,
      ),
      child: Icon(
        LucideIcons.chevronRight,
        size: 15.w,
        color: AppTheme.primaryOrange,
      ),
    );
  }
}

/// Exact Figma Property Card used in Home ("Near by You") and Explore 2-col grid
class FigmaPropertyCard extends StatelessWidget {
  final String imageUrl;
  final String priceLabel;
  final String location;
  final String bhkLabel;
  final String areaLabel;
  final bool isVerified;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback? onSaveTap;
  final double? width;

  const FigmaPropertyCard({
    super.key,
    required this.imageUrl,
    required this.priceLabel,
    required this.location,
    required this.bhkLabel,
    required this.areaLabel,
    this.isVerified = true,
    this.isSaved = false,
    required this.onTap,
    this.onSaveTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16.w),
          border: Border.all(color: context.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image + Badges
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(15.w)),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.45,
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _placeholderImage(),
                          )
                        : _placeholderImage(),
                  ),
                  if (isVerified)
                    Positioned(
                      top: 8.w,
                      left: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.verifiedGreenBg.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(20.w),
                        ),
                        child: Text(
                          'Verified',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.verifiedGreen,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8.w,
                    right: 8.w,
                    child: GestureDetector(
                      onTap: onSaveTap,
                      child: Container(
                        width: 28.w,
                        height: 28.w,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isSaved ? Icons.favorite : Icons.favorite_border,
                          size: 15.w,
                          color: isSaved
                              ? AppTheme.primaryOrange
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details
            Padding(
              padding: EdgeInsets.all(10.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    priceLabel,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        LucideIcons.mapPin,
                        size: 11.w,
                        color: AppTheme.primaryOrange,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          location,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10.5.sp,
                            color: context.secondaryTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Divider(height: 1, color: context.borderColor),
                  SizedBox(height: 7.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        bhkLabel,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                          color: context.primaryTextColor,
                        ),
                      ),
                      Text(
                        areaLabel,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10.5.sp,
                          color: context.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      color: AppTheme.softPeach,
      alignment: Alignment.center,
      child: Icon(
        LucideIcons.house,
        color: AppTheme.primaryOrange.withValues(alpha: 0.5),
        size: 30.w,
      ),
    );
  }
}

/// Exact Figma Green-Check Success Modal (Visit request sent, Booking confirmed, etc.)
Future<void> showFigmaSuccessDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String primaryButtonText,
  required VoidCallback onPrimaryTap,
  String? secondaryButtonText,
  VoidCallback? onSecondaryTap,
}) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: ctx.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.w),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: const BoxDecoration(
                color: AppTheme.verifiedGreenBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.circleCheck,
                color: AppTheme.verifiedGreen,
                size: 34.w,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: ctx.primaryTextColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.5.sp,
                color: ctx.secondaryTextColor,
                height: 1.45,
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 46.h,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onPrimaryTap();
                },
                child: Text(primaryButtonText),
              ),
            ),
            if (secondaryButtonText != null) ...[
              SizedBox(height: 10.h),
              SizedBox(
                width: double.infinity,
                height: 44.h,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onSecondaryTap?.call();
                  },
                  child: Text(secondaryButtonText),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Exact Figma Confirmation Modal (Logout / Delete Account)
Future<void> showFigmaConfirmDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
  required String confirmText,
  required VoidCallback onConfirm,
  Color iconColor = const Color(0xFFEF4444),
}) {
  return showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: ctx.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.w),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24.w),
            ),
            SizedBox(height: 14.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: ctx.primaryTextColor,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12.5.sp,
                color: ctx.secondaryTextColor,
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onConfirm();
                    },
                    child: Text(confirmText),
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
