class AppConstants {
  AppConstants._();

  // ── API ────────────────────────────────────────────────────
  // static const String baseUrl = 'http://192.168.100.119:8000/api/v1/'; // ← your LAN IP for device testing
  static const String baseUrl = 'http://localhost:8000/api/v1/';

  static const int connectTimeoutSeconds = 15;
  static const int receiveTimeoutSeconds = 30;

  static const String activeAccountKey = 'active_account_email';
  static const String accountPrefix = 'account_';
  static const int sessionTimeoutMinutes = 10;
  static const int profileCacheTtlMinutes = 5;
  static const int dashboardCacheTtlMinutes = 2;
  static const int actorCacheTtlMinutes = 10;
}
