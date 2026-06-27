import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/models/profile_model.dart';
import 'package:unified_space/pages/home_page.dart';
import 'package:unified_space/pages/on_boarding_page.dart';
import 'package:unified_space/provider/theme_provider.dart';

class App extends StatelessWidget {
  final ProfileModel? initialProfile;
  const App({super.key, this.initialProfile});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'UniSpace',
      debugShowCheckedModeBanner: false,

      themeMode: themeNotifier.themeMode,

      // --- LIGHT THEME ---
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: themeNotifier.fontFamily, // Dynamic Font
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeNotifier.seedColor, // Dynamic Color
          brightness: Brightness.light,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        // Dynamic Font Size globally
        textTheme: Typography.englishLike2021.apply(
          fontSizeFactor: themeNotifier.textScale,
          bodyColor: Colors.black87,
          displayColor: Colors.black,
        ),
      ),

      // --- DARK THEME ---
      darkTheme: ThemeData(
        useMaterial3: true,
        fontFamily: themeNotifier.fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeNotifier.seedColor,
          brightness: Brightness.dark,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          color: const Color(0xFF1E1E1E),
        ),
        textTheme: Typography.englishLike2021.apply(
          fontSizeFactor: themeNotifier.textScale,
          bodyColor: Colors.white70,
          displayColor: Colors.white,
        ),
      ),
      home: initialProfile == null
          ? const OnBoardingPage()
          : HomePage(profile: initialProfile),
      // home: const HomePage(),
    );
  }
}
