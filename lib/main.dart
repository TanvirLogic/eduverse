// Entry point of the Eduverse application. Initializes providers, theme, and routing.
import 'package:edtech/features/profile/student/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'global/core/di/provider_setup.dart';
import 'global/core/theme/app_theme.dart';
import 'global/core/routes/app_routes.dart';
import 'features/profile/mentor/presentation/mentor_profile_page.dart';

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
        onGenerateRoute: AppRoutes.onGenerateRoute,
        initialRoute: AppRoutes.mentorProfilePage,
        home: const MentorProfilePage(),
      ),
    );
  }
}
