/// Screen that lets the user pick a bank to link.
///
/// Shows a searchable list of banks (from the JWT-protected `/bankslist`) and,
/// on selection, proceeds to [AddAccountScreen] which runs the aggregation
/// link → exchange flow. Pushed from the dashboard; pops `true` when a
/// connection was successfully linked.
library;

import 'package:flutter/material.dart';
import 'package:open_finance_app/features/connections/add_account_screen.dart';
import 'package:open_finance_app/models/bank_model.dart';
import 'package:open_finance_app/services/bank_service.dart';
import 'package:open_finance_app/theme/colors.dart';
import 'package:open_finance_app/widgets/bank_list.dart';

class AddConnectionScreen extends StatefulWidget {
  final int clientID;

  const AddConnectionScreen({super.key, required this.clientID});

  @override
  State<AddConnectionScreen> createState() => _AddConnectionScreenState();
}

class _AddConnectionScreenState extends State<AddConnectionScreen> {
  final _bankService = BankService();
  final TextEditingController _searchController = TextEditingController();

  int? _selectedBankIndex;
  List<Bank> _allBanks = [];
  List<Bank> _filteredBanks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBanks();
    _searchController.addListener(_filterBanks);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBanks() async {
    setState(() => _isLoading = true);
    try {
      final banks = await _bankService.fetchBanks();
      setState(() {
        _allBanks = banks;
        _filteredBanks = List.from(banks);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading banks: $e')),
        );
      }
    }
  }

  void _filterBanks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBanks = _allBanks
          .where((bank) => bank.name.toLowerCase().contains(query))
          .toList();
    });
  }

  void _selectBank(int index) {
    setState(() {
      _selectedBankIndex = _selectedBankIndex == index ? null : index;
    });
  }

  Future<void> _connectToSelectedBank() async {
    if (_selectedBankIndex == null) return;
    final selectedBank = _filteredBanks[_selectedBankIndex!];

    final linked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddAccountScreen(
          bankId: selectedBank.bankId,
          bankName: selectedBank.name,
          clientID: widget.clientID,
        ),
      ),
    );

    if (linked == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: const Text('Link an account',
            style: TextStyle(color: AppColors.textSecondary)),
        iconTheme: const IconThemeData(color: AppColors.textSecondary),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          _isLoading
              ? const Expanded(
                  child: Center(child: CircularProgressIndicator()))
              : Expanded(
                  child: BankList(
                    banks: _filteredBanks,
                    selectedBankIndex: _selectedBankIndex,
                    onBankSelected: _selectBank,
                  ),
                ),
          _buildConnectButton(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search for your bank...',
          prefixIcon:
              const Icon(Icons.search, color: AppColors.primaryColor),
          filled: true,
          fillColor: AppColors.primaryBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildConnectButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed:
              _selectedBankIndex != null ? _connectToSelectedBank : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Connect'),
        ),
      ),
    );
  }
}
