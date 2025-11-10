import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calorieslens/main.dart';
import 'package:calorieslens/screens/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:calorieslens/providers/food_provider.dart';
import 'package:calorieslens/providers/user_provider.dart';
import 'package:calorieslens/providers/theme_provider.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    // Build our Calories Lens app
    await tester.pumpWidget(const MyApp());

    // Verify the app builds successfully without errors
    // If we reach here, the test passes
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Splash screen is shown on app start', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const MyApp());

    // Verify that splash screen is displayed initially
    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('App contains all required providers', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const MyApp());

    // Verify that all providers are available
    expect(find.byType(ChangeNotifierProvider<FoodProvider>), findsAtLeast(1));
    expect(find.byType(ChangeNotifierProvider<UserProvider>), findsAtLeast(1));
    expect(find.byType(ChangeNotifierProvider<ThemeProvider>), findsAtLeast(1));
  });

  testWidgets('App has correct title', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const MyApp());

    // Verify the app title in MaterialApp
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, 'CaloriesLens');
  });

  testWidgets('App uses MaterialApp with correct configuration', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const MyApp());

    // Verify MaterialApp configuration
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.debugShowCheckedModeBanner, false);
    expect(materialApp.theme, isNotNull);
    expect(materialApp.darkTheme, isNotNull);
  });
}