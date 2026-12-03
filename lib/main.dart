import 'package:flutter/material.dart';

import 'data/protestant_canon.dart';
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
  runApp(BibliaApp(storage: storage));
}

class BibliaApp extends StatelessWidget {
  const BibliaApp({super.key, required this.storage});

  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bíblia: Memorização',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5)),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: HomeScreen(storage: storage),
    );
  }
}
