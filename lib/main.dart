import 'package:flutter/material.dart';
import 'core/locator.dart';
import 'pages/cities_page.dart';

/// Инициализирует Flutter и зависимости перед запуском приложения.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  runApp(const CitiesApp());
}

class CitiesApp extends StatelessWidget {
  const CitiesApp({super.key});

  /// Настраивает тему и стартовый экран приложения «Города мира».
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Города мира',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF176B69),
      scaffoldBackgroundColor: const Color(0xFFF4F7F6),
    ),
    home: const CitiesPage(),
  );
}
