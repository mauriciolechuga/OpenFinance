/// Fetches the list of banks the user can link, via the JWT-protected
/// `GET /bankslist` endpoint. Falls back to a small static list if the call
/// fails so the link UI is still usable offline / before seeding.
library;

import 'package:open_finance_app/api/api_endpoints.dart';
import 'package:open_finance_app/models/bank_model.dart';
import 'package:open_finance_app/services/api_client.dart';

class BankService {
  BankService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<List<Bank>> fetchBanks() async {
    try {
      final json = await _api.get(ApiEndpoints.banks) as List<dynamic>;
      return json
          .map((bank) => Bank.fromJson(bank as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Fallback bank data in case of a network/parse error.
      return [
        Bank(name: 'Royal Bank of Canada', logo: null, bankId: 3),
        Bank(name: 'TD Bank', logo: null, bankId: 1),
        Bank(name: 'Scotiabank', logo: null, bankId: 2),
      ];
    }
  }
}
