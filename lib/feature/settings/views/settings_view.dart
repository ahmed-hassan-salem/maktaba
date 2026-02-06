import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("الخصائص"), centerTitle: true),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "المظهر",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            title: const Text("الوضع الليلي"),
            secondary: const Icon(Icons.dark_mode),
            value: themeMode == ThemeMode.dark,
            onChanged: (bool value) {
              // Update the theme state manually
              ref.read(themeProvider.notifier).toggleTheme(value);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("اللغة"),
            trailing: const Text("العربية"),
            leading: const Icon(Icons.language),
            onTap: () {
              // Future implementation for localization
            },
          ),
        ],
      ),
    );
  }
}
