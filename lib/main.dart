import 'package:flutter/material.dart';
import 'screens_intro.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NDKC Market',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Set the primary color to NDKC Green
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF05A814)),
        useMaterial3: true,
        // Ensure buttons use the green theme by default
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF05A814),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}