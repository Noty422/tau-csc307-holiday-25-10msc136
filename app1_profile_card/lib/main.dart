import 'package:material_ui/material_ui.dart';

import 'screens/profile_screen.dart';

void main() => runApp(const ProfileApp());

class ProfileApp extends StatefulWidget {
  const ProfileApp({super.key});

  @override
  State<ProfileApp> createState() => _ProfileAppState();
}

class _ProfileAppState extends State<ProfileApp> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    const indigo = Color(0xFF4F46E5);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: indigo,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F5F9),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: indigo,
          brightness: Brightness.dark,
          surface: const Color(0xFF181F34),
        ),
        scaffoldBackgroundColor: const Color(0xFF101526),
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: ProfileScreen(
        isDark: isDark,
        onThemeChanged: (value) => setState(() => isDark = value),
      ),
    );
  }
}
