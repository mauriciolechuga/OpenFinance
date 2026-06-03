import 'package:flutter/material.dart';
import 'package:open_finance_app/models/holding.dart';
import 'package:open_finance_app/services/portfolio_service.dart';
import 'package:open_finance_app/theme/colors.dart';
import 'package:open_finance_app/utils/formatters.dart';

/// Lists the client's security holdings from `GET /portfolio/holdings`.
class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  final _portfolio = PortfolioService();
  late Future<List<Holding>> _future;

  @override
  void initState() {
    super.initState();
    _future = _portfolio.fetchHoldings();
  }

  Future<void> _refresh() async {
    setState(() => _future = _portfolio.fetchHoldings());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: const Text('Holdings',
            style: TextStyle(color: AppColors.textSecondary)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Holding>>(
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
            final holdings = snapshot.data!;
            if (holdings.isEmpty) {
              return const _Scrollable(
                child: _Message(
                    icon: Icons.show_chart,
                    color: AppColors.dividerColor,
                    text: 'No holdings yet. Link a brokerage account to see them.'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: holdings.length,
              itemBuilder: (context, i) => _HoldingTile(holding: holdings[i]),
            );
          },
        ),
      ),
    );
  }
}

class _HoldingTile extends StatelessWidget {
  final Holding holding;
  const _HoldingTile({required this.holding});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.cardBackground,
      child: ListTile(
        title: Text('${holding.symbol} · ${holding.securityName}'),
        subtitle: Text(
            '${formatQuantity(holding.quantity)} @ ${formatMoney(holding.lastPrice)}'),
        trailing: Text(
          formatMoney(holding.marketValue),
          style: const TextStyle(fontWeight: FontWeight.bold),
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
