import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_finance_app/features/login/login_screen.dart';
import 'package:open_finance_app/main.dart';

void main() {
  testWidgets('App renders and starts on the login screen', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    // A cold start is unauthenticated (in-memory session), so login is shown.
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Login screen shows the sign-up and continue actions',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
