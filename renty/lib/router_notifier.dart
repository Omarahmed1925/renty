import 'dart:async';
import 'package:flutter/widgets.dart';

/// Simple wrapper so GoRouter can listen to FirebaseAuth changes.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyOnAuthChange = stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> notifyOnAuthChange;

  @override
  void dispose() {
    notifyOnAuthChange.cancel();
    super.dispose();
  }
}
