/// API endpoint URLs for the OpenFinance backend (.NET minimal API).
///
/// All paths below correspond to the Phase-1 aggregation backend. Every endpoint
/// except [login] / [signup] requires a JWT (`Authorization: Bearer <token>`),
/// which is attached centrally by `ApiClient`.
class ApiEndpoints {
  /// Base URL for all API endpoints.
  ///
  /// Dev defaults to the **Android emulator** host, which maps `10.0.2.2` to the
  /// host machine's `localhost`. For other targets change this to:
  ///   - iOS simulator:    http://localhost:5280
  ///   - physical device:  http://<your-LAN-IP>:5280  (same Wi-Fi as the backend)
  /// The backend serves plain HTTP on :5280 in dev (see docs/SECRETS.md).
  static const String baseUrl = 'http://10.0.2.2:5280';

  // --- Authentication (anonymous) ---
  static const String login = '$baseUrl/authentication/login';
  static const String signup = '$baseUrl/authentication/signup';

  // --- Banks (JWT) ---
  static const String banks = '$baseUrl/bankslist';

  // --- Aggregation / link flow (JWT) ---
  static const String link = '$baseUrl/connections/link';
  static const String exchange = '$baseUrl/connections/exchange';
  static String sync(int connectionId) => '$baseUrl/connections/$connectionId/sync';

  // --- Portfolio read models (JWT) ---
  static const String netWorth = '$baseUrl/portfolio/networth';

  /// Net-worth-over-time series. Pass [days] to limit to the last N calendar
  /// days; omit it for the full history.
  static String netWorthHistory({int? days}) =>
      days == null || days <= 0
          ? '$baseUrl/portfolio/networth/history'
          : '$baseUrl/portfolio/networth/history?days=$days';

  static const String accounts = '$baseUrl/portfolio/accounts';
  static const String holdings = '$baseUrl/portfolio/holdings';
  static const String transactions = '$baseUrl/portfolio/transactions';

  // --- Legacy endpoints (PARKED) ---
  // These back the older manual-portfolio screens that are no longer wired into
  // navigation. The backend no longer exposes most of them; they remain only so
  // the parked screens keep compiling. Do not use in Phase-1 flows.
  static String addConnection = '$baseUrl/clients/AddNewConnection';
  static String assetsSummary(int clientID) => '$baseUrl/clients/$clientID/AssetsSummary';
  static String portfolioTotalAmount(int clientID) => '$baseUrl/clients/$clientID/PortfolioTotalAmount';
  static String getClientData(int clientID) => '$baseUrl/clients/$clientID/ClientProfile';
  static String updateClientData() => '$baseUrl/clients/ClientProfile';
  static String connections(int clientID) => '$baseUrl/clients/$clientID/GetAllConnections';
  static String updateStatusConnection() => '$baseUrl/clients/EnableDisableConnection';
  static String assetsDetails(int clientID) => '$baseUrl/clients/$clientID/AssetsDetails';
  static String statements(int clientID) => '$baseUrl/statement/$clientID/ClientStatement';
  static String profitReport(int clientID) => '$baseUrl/report/$clientID/ProfitReport';
}
