import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'services/app_settings_service.dart';
import 'services/app_notification_service.dart';
import 'core/app_colors.dart';
import 'models/app_user.dart';

import 'screens/create_account_screen.dart';
import 'screens/doctor/doctor_main_screen.dart';
import 'screens/join_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_7_screen.dart';
import 'screens/onboarding_9_screen.dart';
import 'screens/patient/patient_main_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await AppSettingsService.instance.initialize();
  await AppNotificationService.instance.initialize();

  runApp(const GaitGuardApp());
}

class GaitGuardApp extends StatelessWidget {
  const GaitGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance;

    return ValueListenableBuilder<AppThemeMode>(
      valueListenable: settings.themeMode,
      builder: (context, appThemeMode, _) {
        return ValueListenableBuilder<double>(
          valueListenable: settings.fontScale,
          builder: (context, fontScale, _) {
            return MaterialApp(
              title: 'GaitGuard',
              debugShowCheckedModeBanner: false,
              themeMode: _toFlutterThemeMode(appThemeMode),
              theme: _lightTheme(),
              darkTheme: _darkTheme(),
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(fontScale),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              initialRoute: SplashScreen.routeName,
              routes: {
                SplashScreen.routeName: (context) => const SplashScreen(),
                Onboarding7Screen.routeName: (context) => const Onboarding7Screen(),
                Onboarding9Screen.routeName: (context) => const Onboarding9Screen(),
                CreateAccountScreen.routeName: (context) => const CreateAccountScreen(),
                LoginScreen.routeName: (context) => const LoginScreen(),
                DoctorMainScreen.routeName: (context) => const DoctorMainScreen(),
              },
              onGenerateRoute: (settings) {
                if (settings.name == JoinScreen.routeName) {
                  final args = settings.arguments;
                  if (args is AppUser) {
                    return MaterialPageRoute(
                      builder: (context) => JoinScreen(user: args),
                    );
                  }
                  return _errorRoute('Missing user data for JoinScreen.');
                }

                if (settings.name == PatientMainScreen.routeName) {
                  final args = settings.arguments;
                  if (args is AppUser) {
                    return MaterialPageRoute(
                      builder: (context) => PatientMainScreen(user: args),
                    );
                  }
                  return _errorRoute('Missing user data for PatientMainScreen.');
                }

                return _errorRoute('Route not found: ${settings.name}');
              },
            );
          },
        );
      },
    );
  }

  ThemeData _lightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryBlue,
      brightness: Brightness.light,
    );
    return ThemeData(
      fontFamily: 'Arial',
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      cardColor: Colors.white,
      canvasColor: Colors.white,
      textTheme: ThemeData.light().textTheme.apply(
            bodyColor: AppColors.darkText,
            displayColor: AppColors.darkText,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  ThemeData _darkTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryBlue,
      brightness: Brightness.dark,
    );
    return ThemeData(
      fontFamily: 'Arial',
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkSurface,
      canvasColor: AppColors.darkBackground,
      textTheme: ThemeData.dark().textTheme.apply(
            bodyColor: AppColors.darkTextPrimary,
            displayColor: AppColors.darkTextPrimary,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  ThemeMode _toFlutterThemeMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
