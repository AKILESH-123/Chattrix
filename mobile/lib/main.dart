import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';

import 'core/theme/theme_provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:google_sign_in/google_sign_in.dart';
import 'core/constants/app_constants.dart';

import 'features/calls/call_manager.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Run the Flutter app UI immediately so splash screen renders without delay
  runApp(
    const ProviderScope(
      child: ChattrixApp(),
    ),
  );

  // Initialize background services concurrently
  _initializeServices();
}

Future<void> _initializeServices() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }

  try {
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConstants.googleServerClientId,
    );
  } catch (e) {
    debugPrint("GoogleSignIn init error: $e");
  }

  // Initialize global CallManager listener for incoming WebRTC calls
  CallManager().init();
}

class ChattrixApp extends ConsumerWidget {
  const ChattrixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      navigatorKey: CallManager.navigatorKey,
      title: 'Chattrix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}

