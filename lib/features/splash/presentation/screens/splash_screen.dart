import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sampatti_bazar/core/theme/app_theme.dart';
import 'package:sampatti_bazar/core/utils/responsive.dart';
import 'package:sampatti_bazar/core/utils/routing_utils.dart';
import 'package:sampatti_bazar/features/auth/data/auth_repository.dart';
import 'package:sampatti_bazar/features/auth/data/user_repository.dart';
import 'package:sampatti_bazar/shared/widgets/figma_components.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final cachedUser = await ref.read(userRepositoryProvider).getCachedUser();

    if (cachedUser != null) {
      if (!mounted) return;
      RoutingUtils.navigateByRole(context, cachedUser.role);
      return;
    }

    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      context.go('/welcome');
    } else {
      try {
        final profile = await ref.read(userRepositoryProvider).getUser(user.uid);
        if (!mounted) return;
        if (profile == null) {
          context.go('/onboarding');
        } else {
          RoutingUtils.navigateByRole(context, profile.role);
        }
      } catch (e) {
        if (!mounted) return;
        context.go('/onboarding');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.15),
            radius: 0.9,
            colors: [
              Color(0xFFFFEFE4),
              AppTheme.surfaceLight,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              const SampattiLogo(fontSize: 34, showTagline: true),
              const Spacer(),
              SizedBox(
                width: 24.w,
                height: 24.w,
                child: const CircularProgressIndicator(
                  color: AppTheme.primaryOrange,
                  strokeWidth: 2.5,
                ),
              ),
              SizedBox(height: 36.h),
            ],
          ),
        ),
      ),
    );
  }
}
