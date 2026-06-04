import 'package:open_finance_app/api/api_endpoints.dart';
import 'package:open_finance_app/models/account.dart';
import 'package:open_finance_app/models/holding.dart';
import 'package:open_finance_app/models/net_worth.dart';
import 'package:open_finance_app/models/net_worth_history.dart';
import 'package:open_finance_app/models/transaction.dart';
import 'package:open_finance_app/services/api_client.dart';

/// Reads the Phase-1 portfolio models. Client identity is taken from the JWT on
/// the backend, so these calls take no client id.
class PortfolioService {
  PortfolioService({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<NetWorth> fetchNetWorth() async {
    final json = await _api.get(ApiEndpoints.netWorth);
    return NetWorth.fromJson(json as Map<String, dynamic>);
  }

  /// Net-worth history series. Pass [days] to limit to the last N calendar days.
  Future<NetWorthHistory> fetchNetWorthHistory({int? days}) async {
    final json = await _api.get(ApiEndpoints.netWorthHistory(days: days));
    return NetWorthHistory.fromJson(json as Map<String, dynamic>);
  }

  Future<List<Account>> fetchAccounts() async {
    final json = await _api.get(ApiEndpoints.accounts) as List<dynamic>;
    return json
        .map((e) => Account.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Holding>> fetchHoldings() async {
    final json = await _api.get(ApiEndpoints.holdings) as List<dynamic>;
    return json
        .map((e) => Holding.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Transaction>> fetchTransactions() async {
    final json = await _api.get(ApiEndpoints.transactions) as List<dynamic>;
    return json
        .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
