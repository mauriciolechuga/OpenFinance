import 'package:flutter_test/flutter_test.dart';
import 'package:open_finance_app/models/account.dart';
import 'package:open_finance_app/models/auth_response.dart';
import 'package:open_finance_app/models/holding.dart';
import 'package:open_finance_app/models/net_worth.dart';
import 'package:open_finance_app/models/net_worth_history.dart';
import 'package:open_finance_app/models/sync_result.dart';
import 'package:open_finance_app/models/transaction.dart';

/// Verifies the Phase-1 models parse the backend's camelCase JSON contract.
void main() {
  test('AuthResponse.fromJson reads camelCase keys', () {
    final auth = AuthResponse.fromJson(
        {'clientId': 1, 'clientName': 'Mauricio', 'token': 'jwt-abc'});
    expect(auth.clientId, 1);
    expect(auth.clientName, 'Mauricio');
    expect(auth.token, 'jwt-abc');
  });

  test('Account.fromJson handles nullable subtype/availableBalance', () {
    final account = Account.fromJson({
      'accountId': 10,
      'name': 'Everyday Chequing',
      'type': 'Chequing',
      'subtype': null,
      'currency': 'CAD',
      'currentBalance': 1234.56,
      'availableBalance': null,
    });
    expect(account.accountId, 10);
    expect(account.type, 'Chequing');
    expect(account.subtype, isNull);
    expect(account.currentBalance, 1234.56);
    expect(account.availableBalance, isNull);
  });

  test('Holding.fromJson parses integer prices as doubles', () {
    final holding = Holding.fromJson({
      'holdingId': 5,
      'symbol': 'VFV.TO',
      'securityName': 'Vanguard S&P 500',
      'quantity': 10,
      'lastPrice': 100,
      'marketValue': 1000,
      'costBasis': null,
    });
    expect(holding.symbol, 'VFV.TO');
    expect(holding.quantity, 10.0);
    expect(holding.marketValue, 1000.0);
    expect(holding.costBasis, isNull);
  });

  test('Transaction.fromJson parses date and credit flag', () {
    final txn = Transaction.fromJson({
      'transactionId': 7,
      'date': '2026-06-01T00:00:00Z',
      'amount': 2500.0,
      'currency': 'CAD',
      'description': 'Payroll',
      'category': 'Income',
      'type': 'Credit',
    });
    expect(txn.transactionId, 7);
    expect(txn.isCredit, isTrue);
    expect(txn.date.year, 2026);
  });

  test('NetWorth.fromJson reads value and currency', () {
    final nw = NetWorth.fromJson({
      'clientId': 1,
      'netWorth': 26290.27,
      'currency': 'CAD',
      'timestamp': '2026-06-02T12:00:00Z',
    });
    expect(nw.netWorth, 26290.27);
    expect(nw.currency, 'CAD');
  });

  test('NetWorthHistory.fromJson parses the points series', () {
    final history = NetWorthHistory.fromJson({
      'clientId': 1,
      'points': [
        {'date': '2026-06-01T00:00:00Z', 'netWorth': 25000, 'currency': 'CAD'},
        {'date': '2026-06-02T00:00:00Z', 'netWorth': 26290.27, 'currency': 'CAD'},
      ],
      'timestamp': '2026-06-02T12:00:00Z',
    });
    expect(history.clientId, 1);
    expect(history.points, hasLength(2));
    expect(history.points.first.netWorth, 25000.0);
    expect(history.points.last.netWorth, 26290.27);
    expect(history.currency, 'CAD');
  });

  test('NetWorthHistory.fromJson handles an empty series', () {
    final history = NetWorthHistory.fromJson({
      'clientId': 1,
      'points': <dynamic>[],
      'timestamp': '2026-06-02T12:00:00Z',
    });
    expect(history.points, isEmpty);
    expect(history.currency, 'CAD');
  });

  test('SyncResult.fromJson reads counts', () {
    final result = SyncResult.fromJson({
      'connectionId': 1,
      'accounts': 3,
      'holdings': 2,
      'transactions': 4,
      'syncedAt': '2026-06-02T12:00:00Z',
    });
    expect(result.connectionId, 1);
    expect(result.accounts, 3);
    expect(result.holdings, 2);
    expect(result.transactions, 4);
  });
}
