import 'package:flutter/material.dart';

import 'bible_search_screen.dart';
import 'service_locator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies();
  runApp(BibleApp(hasApiKey: apiKey.isNotEmpty));
}

class BibleApp extends StatelessWidget {
  const BibleApp({super.key, required this.hasApiKey});

  final bool hasApiKey;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Слово рядом',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090909),
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          onPrimary: Colors.black,
          secondary: Color(0xFFBDBDBD),
          onSecondary: Colors.black,
          surface: Color(0xFF171717),
          onSurface: Colors.white,
          error: Color(0xFFFF6B6B),
          onError: Colors.black,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF090909),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF171717),
          hintStyle: const TextStyle(color: Color(0xFF888888)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Color(0xFF333333)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Colors.white),
          ),
        ),
      ),
      home: BibleSearchScreen(hasApiKey: hasApiKey),
    );
  }
}
