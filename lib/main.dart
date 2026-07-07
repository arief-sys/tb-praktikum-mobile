import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/admin_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = authProvider.isDarkMode;

    return MaterialApp(
      title: 'BinaMart',
      debugShowCheckedModeBanner: false,
      
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.primaryColor,
          brightness: Brightness.light,
          primary: AppConstants.primaryColor,
          secondary: AppConstants.secondaryColor,
          tertiary: AppConstants.accentColor,
          surface: AppConstants.surfaceColor,
        ),
        scaffoldBackgroundColor: AppConstants.backgroundColor,
        cardColor: AppConstants.surfaceColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppConstants.textPrimaryColor,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          centerTitle: true,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: AppConstants.primaryColor.withOpacity(0.12),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.textPrimaryColor),
          ),
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.darkPrimaryColor,
          brightness: Brightness.dark,
          primary: AppConstants.darkPrimaryColor,
          secondary: AppConstants.darkSecondaryColor,
          surface: AppConstants.darkSurfaceColor,
        ),
        scaffoldBackgroundColor: AppConstants.darkBackgroundColor,
        cardColor: AppConstants.darkSurfaceColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppConstants.darkSurfaceColor,
          foregroundColor: AppConstants.darkTextPrimary,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          centerTitle: true,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppConstants.darkSurfaceColor,
          indicatorColor: AppConstants.darkPrimaryColor.withOpacity(0.15),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.darkTextPrimary),
          ),
        ),
      ),
      
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      
      home: const SplashScreen(),
    );
  }
}
