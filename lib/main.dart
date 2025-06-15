import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'services/settings_service.dart';
import 'services/consent_service.dart';
import 'providers/redo_provider.dart';
import 'providers/theme_provider.dart';
import 'widgets/redo_home_page.dart';
import 'widgets/splash_screen.dart';
// Importing the necessary packages and files

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize shared preferences
  final prefs = await SharedPreferences.getInstance();
  
  // Initialize consent service
  try {
    final consentService = ConsentService();
    await consentService.initialize();
  } catch (e) {
    print('Error initializing consent service: $e');
  }
  
  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final settingsService = SettingsService(prefs);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => settingsService),
        ChangeNotifierProvider(create: (_) => ThemeProvider(settingsService)),
        ChangeNotifierProvider(create: (_) => RedoProvider(settingsService)),
      ],
      child: Consumer3<ThemeProvider, RedoProvider, SettingsService>(
        builder: (context, themeProvider, redoProvider, settingsService, child) {
          
          // Fallback color if primaryColor is invalid
          final primaryColor = themeProvider.primaryColor ?? Colors.blue;
          try {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Redo List',
              theme: ThemeData(
                primaryColor: primaryColor,
                scaffoldBackgroundColor: Colors.white,
                appBarTheme: AppBarTheme(
                  backgroundColor: primaryColor,
                  titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
                  iconTheme: const IconThemeData(color: Colors.white),
                ),
                floatingActionButtonTheme: FloatingActionButtonThemeData(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
                cardTheme: const CardTheme(
                  elevation: 2,
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                textTheme: const TextTheme(
                  bodyMedium: TextStyle(color: Colors.black87),
                ),
                colorScheme: ColorScheme.fromSeed(
                  seedColor: primaryColor,
                ),
                primarySwatch: MaterialColor(
                  primaryColor.value,
                  {
                    50: primaryColor,
                    100: primaryColor,
                    200: primaryColor,
                    300: primaryColor,
                    400: primaryColor,
                    500: primaryColor,
                    600: primaryColor,
                    700: primaryColor,
                    800: primaryColor,
                    900: primaryColor,
                  },
                ),
              ),
              home: redoProvider.isLoading
                  ? const SplashScreen()
                  : RedoHomePage(
                      settingsService: settingsService,
                      primaryColor: primaryColor,
                      key: const Key('redo_home_page'),
                      onColorThemeChanged: (color) {
                        context.read<ThemeProvider>().setColorTheme(color);
                      },
                    ),
            );
          } catch (e, stackTrace) {
            // Log error and show fallback UI
            debugPrint('Error building MaterialApp: $e\n$stackTrace');
            return const MaterialApp(
              title: 'Redo List',
              home: Scaffold(
                body: Center(
                  child: Text('Error loading theme. Please restart the app.'),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}