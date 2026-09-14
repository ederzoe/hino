import 'package:flutter/material.dart';
import 'package:hinos/home_nova_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final lightColorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF079ED5),
      brightness: Brightness.light,
    ).copyWith(
      primary: const Color(0xFF079ED5),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFCBEFFF),
      onPrimaryContainer: const Color(0xFF003547),
      secondary: const Color(0xFFFFD84D),
      onSecondary: const Color(0xFF302800),
      secondaryContainer: const Color(0xFFFFECA5),
      onSecondaryContainer: const Color(0xFF332600),
      tertiary: const Color(0xFF27C3C8),
      onTertiary: const Color(0xFF003738),
      tertiaryContainer: const Color(0xFFB2F1F2),
      onTertiaryContainer: const Color(0xFF003738),
      surface: const Color(0xFFFFFCF3),
      onSurface: const Color(0xFF263238),
    );

    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF52C7F0),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF52C7F0),
      onPrimary: const Color(0xFF003544),
      primaryContainer: const Color(0xFF07536B),
      onPrimaryContainer: const Color(0xFFCBEFFF),
      secondary: const Color(0xFFFFD84D),
      onSecondary: const Color(0xFF302800),
      secondaryContainer: const Color(0xFF5B4A00),
      onSecondaryContainer: const Color(0xFFFFECA5),
      tertiary: const Color(0xFF49D5D8),
      onTertiary: const Color(0xFF003738),
      tertiaryContainer: const Color(0xFF07575A),
      onTertiaryContainer: const Color(0xFFB2F1F2),
      surface: const Color(0xFF101A1F),
      onSurface: const Color(0xFFF5FAFC),
    );

    return MaterialApp(
      home: const HomeNovaPage(),
      title: "Hinos",
      themeMode: ThemeMode.system,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: lightColorScheme,
        scaffoldBackgroundColor: const Color(0xFFFFFCF3),
        cardTheme: const CardThemeData(color: Colors.white),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: darkColorScheme,
        scaffoldBackgroundColor: const Color(0xFF101A1F),
        cardTheme: const CardThemeData(color: Color(0xFF19272D)),
        useMaterial3: true,
      ),
    );
  }
}
