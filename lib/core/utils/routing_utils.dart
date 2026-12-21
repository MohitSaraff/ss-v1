import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sampatti_bazar/core/utils/user_role.dart';

class RoutingUtils {
  /// Map a user role to its corresponding application route.
  static String getRouteByRole(String? role) {
    switch (UserRole.normalize(role)) {
      case UserRole.builderAgent:
        return '/provider/builder';
      case UserRole.constructionPartner:
        return '/provider/construction';
      case UserRole.legalAdvisor:
        return '/provider/legal';
      case UserRole.materialVendor:
        return '/provider/marketplace';
      case UserRole.loanExpert:
        return '/provider/finance';
      case UserRole.packersMovers:
        return '/provider/movers';
      default:
        return '/home';
    }
  }

  /// Perform navigation based on the user's role.
  static void navigateByRole(BuildContext context, String? role) {
    context.go(getRouteByRole(role));
  }
}
