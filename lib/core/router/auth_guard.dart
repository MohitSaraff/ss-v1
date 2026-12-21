import 'dart:async';

import 'package:flutter/foundation.dart';

/// Routes reachable without a session.
const Set<String> publicRoutes = {'/', '/welcome', '/login', '/otp'};

/// Returns where to send the user, or null to allow [location].
///
/// Signed-out users are sent to `/login` for anything outside [publicRoutes].
/// The splash screen (`/`) decides where signed-in users land, so they are
/// never redirected here.
String? authRedirect({required bool signedIn, required String location}) {
  if (signedIn || publicRoutes.contains(location)) return null;
  return '/login';
}

/// Re-runs the router redirect whenever [stream] emits (sign-in / sign-out).
class StreamRefreshListenable extends ChangeNotifier {
  StreamRefreshListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
