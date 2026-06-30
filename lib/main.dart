import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app_colors.dart';
import 'pages/opening/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Coba initialize, kalau sudah ada (duplicate), abaikan saja errornya
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    if (e.toString().contains('duplicate-app')) {
      // Firebase sudah terinisialisasi otomatis, tidak masalah
      print('Firebase sudah ada, lanjut...');
    } else {
      rethrow; // error lain tetap dilempar
    }
  }

  // Lock orientasi ke portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const AiQuApp());
}

class AiQuApp extends StatelessWidget {
  const AiQuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AiQu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}