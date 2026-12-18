import 'package:flutter/foundation.dart';

/// Bridges Riverpod state changes to go_router's `refreshListenable`, so the
/// redirect logic re-runs whenever auth/shop state changes.
class RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}
