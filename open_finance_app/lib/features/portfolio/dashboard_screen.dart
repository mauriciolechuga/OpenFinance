import 'package:flutter/material.dart';
import 'package:open_finance_app/features/connections/add_connection_screen.dart';
import 'package:open_finance_app/models/account.dart';
import 'package:open_finance_app/models/net_worth.dart';
import 'package:open_finance_app/services/portfolio_service.dart';
import 'package:open_finance_app/theme/colors.dart';
import 'package:open_finance_app/utils/formatters.dart';

/// Home screen: shows the client's net worth and their linked accounts, with an
/// entry point to link a new account. Pull to refresh re-fetches both.
class DashboardScreen extends StatefulWidget {
  final int clientID;
  final String clientName;

  const DashboardScreen({
    super.key,
    required this.clientID,
    this.clientName = '',
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardData {
  final NetWorth netWorth;
  final List<Account> accounts;
  _DashboardData(this.netWorth, this.accounts);
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _portfolio = PortfolioService();
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DashboardData> _load() async {
    final results = await Future.wait([
      _portfolio.fetchNetWorth(),
      _portfolio.fetchAccounts(),
    ]);
    return _DashboardData(results[0] as NetWorth, results[1] as List<Account>);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _openConnect() async {
    final linked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddConnectionScreen(clientID: widget.clientID),
      ),
    );
    if (linked == true) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final greeting =
        widget.clientName.isEmpty ? 'Welcome' : 'Hi, ${widget.clientName}';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: Text(greeting,
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          IconButton(
            tooltip: 'Link an account',
            icon: const Icon(Icons.add_link, color: AppColors.textSecondary),
            onPressed: _openConnect,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<_DashboardData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _ErrorState(
                  message: snapshot.error.toString(), onRetry: _refresh);
            }
            final data = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _NetWorthCard(netWorth: data.netWorth),
                const SizedBox(height: 24),
                const Text('Accounts',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (data.accounts.isEmpty)
                  _EmptyAccounts(onConnect: _openConnect)
                else
                  ...data.accounts.map((a) => _AccountTile(account: a)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NetWorthCard extends StatelessWidget {
  final NetWorth netWorth;
  const _NetWorthCard({required this.netWorth});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Net worth',
              style: TextStyle(color: AppColors.secondaryColor, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            formatMoney(netWorth.netWorth, netWorth.currency),
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 30,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text('As of ${formatDate(netWorth.timestamp)}',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  final Account account;
  const _AccountTile({required this.account});

  @override
  Widget build(BuildContext context) {
    final subtitle = account.subtype == null
        ? account.type
        : '${account.type} · ${account.subtype}';
    return Card(
      color: AppColors.cardBackground,
      child: ListTile(
        leading: const Icon(Icons.account_balance, color: AppColors.primaryColor),
        title: Text(account.name),
        subtitle: Text(subtitle),
        trailing: Text(
          formatMoney(account.currentBalance, account.currency),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _EmptyAccounts extends StatelessWidget {
  final VoidCallback onConnect;
  const _EmptyAccounts({required this.onConnect});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.link_off, size: 40, color: AppColors.dividerColor),
            const SizedBox(height: 12),
            const Text('No accounts linked yet',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Link a bank to see your balances and holdings.',
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onConnect,
              icon: const Icon(Icons.add_link),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.textSecondary,
              ),
              label: const Text('Link an account'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    // Wrapped in a scrollable so RefreshIndicator still works on error.
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(Icons.error_outline,
                  size: 40, color: AppColors.accentRed),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
