import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';
import 'core/config/app_config.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/task_provider.dart';
import 'screens/login_screen.dart';

Future<void> runEasyDayApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: 'https://hcdedwjjsoiolltywcbe.supabase.co',
    anonKey: 'sb_publishable_c9AmPspHV6A7PmnF--OSGg_pe9u4pTt',
  );

  if (AppConfig.instance.enableLogging) {
    debugPrint('[EasyDay] Запуск у середовищі: ${AppConfig.instance.environment.name}');
  }

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..loadProfile()),
        ChangeNotifierProvider(create: (_) => TaskProvider()..loadTasks()),
      ],
      child: const EasyDayApp(),
    ),
  );
}

Future<void> main() async {
  AppConfig.initProd();
  await runEasyDayApp();
}

class EasyDayApp extends StatelessWidget {
  const EasyDayApp({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer =
  FirebaseAnalyticsObserver(analytics: analytics);

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.instance;

    return MaterialApp(
      title: config.appTitle,
      debugShowCheckedModeBanner: config.showDebugBanner,
      theme: ThemeData(
        fontFamily: 'sans-serif',
        scaffoldBackgroundColor: const Color(0xFFFCFBFC),
      ),
      navigatorObservers: <NavigatorObserver>[observer],
      builder: (context, child) {
        if (!config.isDev || child == null) return child ?? const SizedBox();
        return Stack(
          children: [
            child,
            Positioned(
              top: 36,
              left: 12,
              child: IgnorePointer(
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B58A6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'DEV ENVIRONMENT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      home: const LoginScreen(),
    );
  }
}