// ignore_for_file: use_build_context_synchronously

/// User registration screen for the OpenFinance application.
///
/// Presents a form (name, address, email, password), creates the account via
/// [AuthService] (which stores the returned JWT), and navigates to the main
/// app on success.
library;

import 'package:flutter/material.dart';
import 'package:open_finance_app/features/login/login_screen.dart';
import 'package:open_finance_app/models/auth_response.dart';
import 'package:open_finance_app/navigation/main_navigation.dart';
import 'package:open_finance_app/services/auth_service.dart';
import 'package:open_finance_app/theme/colors.dart';
import 'package:open_finance_app/widgets/inputs/fullname_input_field.dart';
import 'package:open_finance_app/widgets/inputs/address_input_field.dart';
import 'package:open_finance_app/widgets/inputs/email_input_field.dart';
import 'package:open_finance_app/widgets/inputs/password_input_field.dart';
import 'package:open_finance_app/widgets/buttons/primary_button.dart';
import 'package:open_finance_app/widgets/buttons/secondary_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  SignupScreenState createState() => SignupScreenState();
}

class SignupScreenState extends State<SignupScreen> {
  /// Matches the backend rule: >= 8 chars with lower + upper + digit + special.
  static final RegExp _passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).{8,}$',
  );

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z]+',
  );

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullnameController = TextEditingController();
  final _addressController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  Future<void> _signupUser() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final auth = await _authService.signup(
        name: _fullnameController.text.trim(),
        address: _addressController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      _goToHome(auth);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToHome(AuthResponse auth) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => MainNavigation(
          clientID: auth.clientId,
          clientName: auth.clientName,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          height: screenHeight,
          child: Column(
            children: [
              Flexible(
                flex: 2,
                child: Center(
                  child: Image.asset(
                    'lib/assets/images/openfinanceapp_icon.png',
                    height: screenHeight * 0.2,
                  ),
                ),
              ),
              Flexible(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Text(
                          'Please enter your details',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: FullnameInputField(
                              controller: _fullnameController),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child:
                              AddressInputField(controller: _addressController),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: EmailInputField(
                            controller: _emailController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!_emailRegex.hasMatch(value)) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 30),
                          child: PasswordInputField(
                            controller: _passwordController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (!_passwordRegex.hasMatch(value)) {
                                return 'Password must be at least 8 characters and include\n'
                                    'upper & lower case, a number and a special character';
                              }
                              return null;
                            },
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                text: 'Login',
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: PrimaryButton(
                                text: 'Continue',
                                onPressed: _signupUser,
                                isLoading: _isLoading,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullnameController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
