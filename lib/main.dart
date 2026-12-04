import 'package:flutter/material.dart';

import 'data/protestant_canon.dart';
import 'logic/app_settings.dart';
import 'logic/storage_service.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(
    protestantCanon.length == 66 &&
        protestantCanon.asMap().entries.every((e) => e.key == e.value.index),
    'O cânon deve ter 66 livros com index sequencial 0..65',
  );
  final storage = await StorageService.create();
  final settings = await AppSettings.create();
  runApp(BibliaApp(storage: storage, settings: settings));
}

class BibliaApp extends StatelessWidget {
  const BibliaApp({
    super.key,
    required this.storage,
    required this.settings,
  });

  final StorageService storage;
  final AppSettings settings;

  ThemeData _buildDarkTheme() {
    const bg = Color(0xFF0E1117);
    const surface = Color(0xFF161B22);
    const primary = Color(0xFFF5A623);

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      surface: surface,
    ).copyWith(
      primary: primary,
      onPrimary: const Color(0xFF1A1204),
      surface: surface,
      surfaceContainerHighest: const Color(0xFF21262D),
      outlineVariant: const Color(0xFF2D333B),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2D333B)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
    );
  }

  ThemeData _buildLightTheme() {
    const bg = Color(0xFFF4F6F9);
    const surface = Color(0xFFFFFFFF);
    const primary = Color(0xFFD97706);

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      surface: surface,
    ).copyWith(
      primary: primary,
      surface: surface,
      surfaceContainerHighest: const Color(0xFFE8ECF2),
      outlineVariant: const Color(0xFFD8DEE6),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFD8DEE6)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Geek Bible',
          debugShowCheckedModeBanner: false,
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: settings.themeMode,
          home: HomeScreen(storage: storage, settings: settings),
        );
      },
    );
  }
}