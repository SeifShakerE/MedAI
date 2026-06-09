// lib/utils/constants.dart

// API Base URLs
const String BASE_URL = "https://oncoscanai.somee.com";

// SharedPreferences Keys
const String KEY_AUTH_TOKEN = "auth_token";
const String KEY_AUTH_USER = "auth_user";
const String KEY_ENTERPRISE_STATUS = "med_ai_enterprise";

// UI Constants
const double kBorderRadius = 12.0;
const double kDefaultPadding = 16.0;

// Helper to construct scan history key per user
String getScanHistoryKey(String email) => "scan_history_$email";
String getLastScanTimeKey(String email) => "last_scan_time_$email";