import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/app.dart';
import 'package:unified_space/models/profile_model.dart';
import 'package:unified_space/provider/theme_provider.dart';
import 'package:unified_space/provider/timer_provider.dart';
import 'package:unified_space/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  final ProfileModel? initialProfile = await storage.loadProfile();

  // Now remove splash screen
  FlutterNativeSplash.remove();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
      ],
      child: App(initialProfile: initialProfile),
    ),
  );
}
