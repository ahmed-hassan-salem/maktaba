import 'package:flutter_riverpod/flutter_riverpod.dart';

// Manual Notifier for navigation
class NavigationNotifier extends Notifier<int> {
  @override
  int build() {
    // Initial state
    return 0;
  }

  void setTab(int index) {
    state = index;
  }
}

// Defining the provider manually
final navigationProvider = NotifierProvider<NavigationNotifier, int>(() {
  return NavigationNotifier();
});
