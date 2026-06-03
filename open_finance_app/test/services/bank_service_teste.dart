import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:open_finance_app/models/bank_model.dart';
import 'package:open_finance_app/services/api_client.dart';
import 'package:open_finance_app/services/bank_service.dart';

/// Tests for [BankService], which now fetches banks through [ApiClient].
void main() {
  group('BankService', () {
    test('fetchBanks_ValidResponse_ReturnsListOfBanks', () async {
      final mockClient = MockClient((request) async {
        final banksJson = jsonEncode([
          {"bankName": "TD Bank", "logo": null, "bankID": 1},
          {"bankName": "RBC", "logo": null, "bankID": 2}
        ]);
        return http.Response(banksJson, 200);
      });
      final service =
          BankService(apiClient: ApiClient(client: mockClient));

      final banks = await service.fetchBanks();

      expect(banks, isA<List<Bank>>());
      expect(banks.length, 2);
      expect(banks.first.name, 'TD Bank');
      expect(banks.last.bankId, 2);
    });

    test('fetchBanks_Non200Response_ReturnsFallbackData', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });
      final service =
          BankService(apiClient: ApiClient(client: mockClient));

      final banks = await service.fetchBanks();

      // Fallback list has 3 banks.
      expect(banks.length, 3);
      expect(banks.first.name, 'Royal Bank of Canada');
    });
  });
}
