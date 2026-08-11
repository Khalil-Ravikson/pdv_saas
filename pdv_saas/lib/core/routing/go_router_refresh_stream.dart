import 'dart:async';

import 'package:flutter/foundation.dart';

/// Faz o `GoRouter` reavaliar `redirect` sempre que [stream] emitir —
/// usado para reagir a mudanças de sessão de autenticação.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
