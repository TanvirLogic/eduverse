// Sets up MaterialApp with global scaffoldMessengerKey for SnackBar-based
// ToastService, light/dark themes, feature-first routing, and Provider DI.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'global/core/di/provider_setup.dart';
import 'global/core/services/toast_service.dart';
import 'global/core/theme/app_theme.dart';
import 'global/core/routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: prefs),
        ...ProviderSetup.providers,
      ],
      child: MaterialApp(
        title: 'Eduverse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        scaffoldMessengerKey: ToastService.scaffoldMessengerKey,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        initialRoute: AppRoutes.splash,
      ),
    );
  }
}
