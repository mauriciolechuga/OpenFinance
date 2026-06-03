import 'package:flutter/material.dart';
import 'package:open_finance_app/features/login/login_screen.dart';
import 'package:open_finance_app/navigation/main_navigation.dart';
import 'package:open_finance_app/services/api_client.dart';
import 'package:open_finance_app/services/auth_storage.dart';
import 'package:open_finance_app/theme/colors.dart';

/// Navigator key used to route to the login screen from outside the widget tree
/// (e.g. when any API call returns 401).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// The entry point of the OpenFinance App.
void main() {
  // Any 401 clears the session and bounces the user back to login.
  ApiClient.instance.onUnauthorized = () {
    rootNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  };
  runApp(const MyApp());
}

/// The root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = AuthStorage.instance;
    // The session is in-memory only, so a cold start always lands on login.
    // When a session exists (e.g. after a future persistence layer is added),
    // we go straight to the main navigation.
    final Widget home = storage.isAuthenticated
        ? MainNavigation(
            clientID: storage.clientId!,
            clientName: storage.clientName ?? '',
          )
        : const LoginScreen();

    return MaterialApp(
      title: 'OpenFinance App',
      navigatorKey: rootNavigatorKey,
      theme: ThemeData(
        primaryColor: AppColors.primaryColor,
        scaffoldBackgroundColor: AppColors.secondaryBackground,
      ),
      home: home,
      debugShowCheckedModeBanner: false,
    );
  }
}
