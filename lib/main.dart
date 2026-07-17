import 'package:flutter/material.dart';

import 'data/app_store.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(FixFlowApp(store: AppStore()..load()));
}

class FixFlowApp extends StatelessWidget {
  const FixFlowApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF102A43);
    const blue = Color(0xFF2F80ED);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FixFlow',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          secondary: const Color(0xFF14B8A6),
          surface: Colors.white,
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
          titleLarge: TextStyle(color: navy, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(color: navy, fontWeight: FontWeight.w700),
          bodyLarge: TextStyle(color: Color(0xFF486581)),
          bodyMedium: TextStyle(color: Color(0xFF627D98)),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE6ECF2)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD9E2EC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD9E2EC)),
          ),
        ),
      ),
      home: HomeScreen(store: store),
    );
  }
}
