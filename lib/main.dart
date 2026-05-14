// Entry point of the Eduverse application. Initializes providers, theme, and routing.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'global/core/di/provider_setup.dart';
import 'global/core/theme/app_theme.dart';
import 'global/core/routes/app_routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: ProviderSetup.providers,
      child: MaterialApp(
        title: 'EdTech App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        initialRoute: AppRoutes.splash,
      ),
    );
  }
}
