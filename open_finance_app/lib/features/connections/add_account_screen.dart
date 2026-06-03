/// Confirmation screen that runs the aggregation link flow for a chosen bank.
///
/// With the backend's MockProvider there is no external bank login: tapping
/// "Connect" calls `POST /connections/link` then `POST /connections/exchange`,
/// which creates a connection and syncs a deterministic snapshot (accounts,
/// holdings, transactions). On success it shows the sync counts and pops `true`
/// so the dashboard refreshes.
library;

import 'package:flutter/material.dart';
import 'package:open_finance_app/models/sync_result.dart';
import 'package:open_finance_app/services/connection_service.dart';
import 'package:open_finance_app/theme/colors.dart';

class AddAccountScreen extends StatefulWidget {
  final int bankId;
  final String bankName;
  final int clientID;

  const AddAccountScreen({
    super.key,
    required this.bankId,
    required this.bankName,
    required this.clientID,
  });

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _connectionService = ConnectionService();
  bool _isLoading = false;
  SyncResult? _result;

  Future<void> _connect() async {
    setState(() => _isLoading = true);
    try {
      // Start the provider link session, then exchange it to create + sync the
      // connection. The MockProvider ignores the public token.
      await _connectionService.createLinkSession();
      final result = await _connectionService.exchange(bankId: widget.bankId);
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Failed to link: ${e.toString().replaceAll('Exception: ', '')}')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: Text('Connect ${widget.bankName}',
            style: const TextStyle(color: AppColors.textSecondary)),
        iconTheme: const IconThemeData(color: AppColors.textSecondary),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _result == null ? _buildConfirm() : _buildResult(_result!),
      ),
    );
  }

  Widget _buildConfirm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        const Icon(Icons.account_balance,
            size: 56, color: AppColors.primaryColor),
        const SizedBox(height: 16),
        Text('Link ${widget.bankName}',
            textAlign: TextAlign.center,
            style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text(
          'We\'ll securely connect this institution and import your accounts, '
          'holdings and transactions.',
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: _isLoading ? null : _connect,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: AppColors.textSecondary, strokeWidth: 2),
                )
              : const Text('Connect'),
        ),
      ],
    );
  }

  Widget _buildResult(SyncResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        const Icon(Icons.check_circle,
            size: 56, color: AppColors.accentGreen),
        const SizedBox(height: 16),
        const Text('Account linked!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _SummaryRow(label: 'Accounts', value: result.accounts),
        _SummaryRow(label: 'Holdings', value: result.holdings),
        _SummaryRow(label: 'Transactions', value: result.transactions),
        const Spacer(),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Done'),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final int value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text('$value',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
