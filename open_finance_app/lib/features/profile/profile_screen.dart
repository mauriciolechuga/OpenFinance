import 'package:flutter/material.dart';
import 'package:open_finance_app/features/login/login_screen.dart';
import 'package:open_finance_app/services/auth_service.dart';
import 'package:open_finance_app/theme/colors.dart';

/// Minimal profile tab: shows the signed-in client and a logout action that
/// clears the session (completing the JWT lifecycle) and returns to login.
class ProfileScreen extends StatelessWidget {
  final String clientName;
  const ProfileScreen({super.key, this.clientName = ''});

  void _logout(BuildContext context) {
    AuthService().logout();
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = clientName.isEmpty ? 'Your account' : clientName;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: const Text('Profile',
            style: TextStyle(color: AppColors.textSecondary)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            const CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primaryColor10,
              child: Icon(Icons.person,
                  size: 44, color: AppColors.primaryColor),
            ),
            const SizedBox(height: 16),
            Text(name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentRed,
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
