import 'package:flutter/material.dart';
import 'package:open_finance_app/features/portfolio/analysis_screen.dart';
import 'package:open_finance_app/features/portfolio/dashboard_screen.dart';
import 'package:open_finance_app/features/portfolio/holdings_screen.dart';
import 'package:open_finance_app/features/portfolio/transactions_screen.dart';
import 'package:open_finance_app/features/profile/profile_screen.dart';
import 'package:open_finance_app/theme/colors.dart';

/// Bottom-navigation shell for the authenticated app: Dashboard, Holdings,
/// Activity (transactions), Trends (net-worth history), and Profile.
class MainNavigation extends StatefulWidget {
  /// The authenticated client's id (sourced from the login/signup response).
  final int clientID;

  /// The authenticated client's display name (for greetings).
  final String clientName;

  const MainNavigation({
    super.key,
    required this.clientID,
    this.clientName = '',
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      DashboardScreen(clientID: widget.clientID, clientName: widget.clientName),
      const HoldingsScreen(),
      const TransactionsScreen(),
      const AnalysisScreen(),
      ProfileScreen(clientName: widget.clientName),
    ];
  }

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.primaryColor,
        selectedItemColor: AppColors.secondaryColor,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.show_chart), label: 'Holdings'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long), label: 'Activity'),
          BottomNavigationBarItem(
              icon: Icon(Icons.trending_up), label: 'Trends'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
