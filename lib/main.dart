import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/feature/navigation/main_nav_screen.dart';
import 'package:maktaba/feature/settings/providers/theme_provider.dart';

void main() {
  // الـ ProviderScope هو المكان الذي تُخزن فيه "حالات" الـ Providers
  runApp(const ProviderScope(child: MaktabaApp()));
}

class MaktabaApp extends ConsumerWidget {
  const MaktabaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // هنا سنقوم بمراقبة "ثيم" التطبيق لاحقاً من الـ SettingsProvider
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'تطبيق المكتبة',
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'), // توجيه التطبيق للغة العربية
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Tajawal', // يفضل استخدام خط عربي أنيق
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Tajawal', // يفضل استخدام خط عربي أنيق
      ),
      home: const MainBottomNavScreen(), // الشاشة التي تحتوي على الـ 4 تبويبات
    );
  }
}
