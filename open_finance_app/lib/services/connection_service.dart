import 'package:open_finance_app/api/api_endpoints.dart';
import 'package:open_finance_app/models/link_session.dart';
import 'package:open_finance_app/models/sync_result.dart';
import 'package:open_finance_app/services/api_client.dart';

/// Drives the aggregation link flow: create a link session, exchange it for a
/// connection (which runs the initial sync), and trigger manual re-syncs.
class ConnectionService {
  ConnectionService({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  /// `POST /connections/link` — starts the provider link flow.
  Future<LinkSession> createLinkSession() async {
    final json = await _api.post(ApiEndpoints.link);
    return LinkSession.fromJson(json as Map<String, dynamic>);
  }

  /// `POST /connections/exchange` — completes the link for [bankId] and runs the
  /// initial sync. With the MockProvider the [publicToken] is a placeholder; a
  /// real provider would pass the token returned by its link UI.
  Future<SyncResult> exchange({
    required int bankId,
    String publicToken = 'mock-public-token',
  }) async {
    final json = await _api.post(
      ApiEndpoints.exchange,
      body: {'bankId': bankId, 'publicToken': publicToken},
    );
    return SyncResult.fromJson(json as Map<String, dynamic>);
  }

  /// `POST /connections/{id}/sync` — manual refresh of an owned connection.
  Future<SyncResult> sync(int connectionId) async {
    final json = await _api.post(ApiEndpoints.sync(connectionId));
    return SyncResult.fromJson(json as Map<String, dynamic>);
  }
}
