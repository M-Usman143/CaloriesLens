import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:calorieslens/providers/food_provider.dart';
import 'package:calorieslens/providers/theme_provider.dart';
import 'package:calorieslens/providers/user_provider.dart';
import 'package:calorieslens/screens/splash_screen.dart';
import 'package:calorieslens/services/ad_service.dart';
import 'package:calorieslens/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart' if (dart.library.io) 'web_stub.dart';

void main() async {
  try {
    // Ensure Flutter is initialized
    WidgetsFlutterBinding.ensureInitialized();
    try {
      // Initialize for web platform
      if (kIsWeb) {
        try {
          usePathUrlStrategy();
        } catch (e) {
          // Ignore errors on non-web platforms
          debugPrint('Error setting URL strategy: $e');
        }
      }
      SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppTheme.backgroundColorLight,
      ));
      
      // Initialize providers
      UserProvider userProvider = UserProvider();
      FoodProvider foodProvider = FoodProvider();
      
      // Initialize providers with error handling
      try {
        await userProvider.initialize();
        debugPrint('UserProvider initialized successfully');
      } catch (e) {
        debugPrint('Error initializing UserProvider: $e');
        // Continue with default values
      }
      
      try {
        await foodProvider.initialize();
        debugPrint('FoodProvider initialized successfully');
      } catch (e) {
        debugPrint('Error initializing FoodProvider: $e');
        // Continue with default values
      }
      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UserProvider>.value(value: userProvider),
            ChangeNotifierProvider<FoodProvider>.value(value: foodProvider),
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ],
          child: const MyApp(),
        ),
      );
      
      // Initialize AdMob AFTER the app is running
      Future.delayed(Duration(seconds: 3), () {
        try {
          AdService.initialize().then((_) {
            debugPrint('AdMob initialized successfully after delay');
          });
        } catch (e) {
          debugPrint('Failed to initialize AdMob after delay: $e');
        }
      });
      
    } catch (e, stackTrace) {
      // Log critical errors but still try to run the app
      debugPrint('Critical error during initialization: $e');
      debugPrint('Stack trace: $stackTrace');
      
      // Run a minimal app that can at least show something
      runApp(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/calories.png',
                    width: 150,
                    height: 150,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'CaloriesLens',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  Text(
                    'Loading app...',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  } catch (e) {
    // Absolute last resort - if Flutter initialization itself fails
    if (kDebugMode) {
      print('Fatal error in initialization: $e');
    }
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Error initializing app: $e'),
          ),
        ),
      ),
    );
  }
}

// Helper function to avoid direct reference to web-specific classes
void usePathUrlStrategy() {
  if (kIsWeb) {
    setUrlStrategy(PathUrlStrategy());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    // Update system UI based on theme mode
    Future.microtask(() {
      if (themeProvider.isDarkMode) {
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppTheme.backgroundColorDark,
        ));
      } else {
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppTheme.backgroundColorLight,
        ));
      }
    });
    
    return MaterialApp(
      title: 'CaloriesLens',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(),
      builder: (context, child) {
        // Apply status bar settings to the entire app
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: themeProvider.isDarkMode 
              ? SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: AppTheme.backgroundColorDark,
                )
              : SystemUiOverlayStyle.dark.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: AppTheme.backgroundColorLight,
                ),
          child: child!,
        );
      },
    );
  }
}
