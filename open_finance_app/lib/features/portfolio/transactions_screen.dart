import 'package:flutter/material.dart';
import 'package:open_finance_app/models/transaction.dart';
import 'package:open_finance_app/services/portfolio_service.dart';
import 'package:open_finance_app/theme/colors.dart';
import 'package:open_finance_app/utils/formatters.dart';

/// Lists the client's recent transactions from `GET /portfolio/transactions`.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _portfolio = PortfolioService();
  late Future<List<Transaction>> _future;

  @override
  void initState() {
    super.initState();
    _future = _portfolio.fetchTransactions();
  }

  Future<void> _refresh() async {
    setState(() => _future = _portfolio.fetchTransactions());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: const Text('Activity',
            style: TextStyle(color: AppColors.textSecondary)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Transaction>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _Scrollable(
                child: _Message(
                    icon: Icons.error_outline,
                    color: AppColors.accentRed,
                    text: snapshot.error.toString()),
              );
            }
            final txns = snapshot.data!;
            if (txns.isEmpty) {
              return const _Scrollable(
                child: _Message(
                    icon: Icons.receipt_long,
                    color: AppColors.dividerColor,
                    text: 'No transactions yet.'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: txns.length,
              itemBuilder: (context, i) => _TransactionTile(txn: txns[i]),
            );
          },
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction txn;
  const _TransactionTile({required this.txn});

  @override
  Widget build(BuildContext context) {
    final isCredit = txn.isCredit;
    final color = isCredit ? AppColors.accentGreen : AppColors.textPrimary;
    final sign = isCredit ? '+' : '-';
    final subtitle = txn.category == null
        ? formatDate(txn.date)
        : '${txn.category} · ${formatDate(txn.date)}';
    return Card(
      color: AppColors.cardBackground,
      child: ListTile(
        leading: Icon(
          isCredit ? Icons.south_west : Icons.north_east,
          color: color,
        ),
        title: Text(txn.description),
        subtitle: Text(subtitle),
        trailing: Text(
          '$sign${formatMoney(txn.amount.abs(), txn.currency)}',
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }
}

class _Scrollable extends StatelessWidget {
  final Widget child;
  const _Scrollable({required this.child});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Center(child: child),
      ),
    ]);
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _Message(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
