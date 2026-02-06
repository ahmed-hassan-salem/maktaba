import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/feature/library/views/category_view.dart';
import 'package:maktaba/feature/library/views/favorites_view.dart';
import 'package:maktaba/feature/library/views/library_view.dart';
import 'package:maktaba/feature/settings/views/settings_view.dart';
import '../../core/constants/app_strings.dart';
import 'providers/navigation_provider.dart';

class MainBottomNavScreen extends ConsumerWidget {
  const MainBottomNavScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watching the manually defined provider
    final selectedIndex = ref.watch(navigationProvider);

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: const [
          LibraryView(),
          FavoritesView(),
          CategoriesView(),
          SettingsView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          // Accessing the notifier manually to change state
          ref.read(navigationProvider.notifier).setTab(index);
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: AppStrings.tabMain,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: AppStrings.tabFavorites,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: AppStrings.tabCategories,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: AppStrings.tabSettings,
          ),
        ],
      ),
    );
  }
}
