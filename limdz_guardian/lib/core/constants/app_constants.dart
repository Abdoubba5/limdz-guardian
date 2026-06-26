/// LIM DZ Guardian — App Constants

abstract class AppConstants {
  // ─── App Info ────────────────────────────────────────────────────────────────
  static const String appName = 'LIM DZ Guardian';
  static const String appNameAr = 'ليم دي زي غارديان';
  static const String tagline = 'أمانك في جيبك';
  static const String taglineEn = 'Personal Safety. Real Protection.';
  static const String version = '1.0.0';
  static const String buildNumber = '1';
  static const String packageName = 'dz.limdz.guardian';

  // ─── Developer Info ──────────────────────────────────────────────────────────
  static const String developer1 = 'Abdelilah Sidiali';
  static const String developer2 = 'Selmi Mohamed Ali';

  // ─── Spacing ─────────────────────────────────────────────────────────────────
  static const double spacingXXS = 2.0;
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;
  static const double spacingXXXL = 32.0;
  static const double spacingHuge = 48.0;
  static const double spacingMassive = 64.0;

  // ─── Border Radius ───────────────────────────────────────────────────────────
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusFull = 100.0;

  // ─── Icon Sizes ──────────────────────────────────────────────────────────────
  static const double iconXS = 12.0;
  static const double iconS = 16.0;
  static const double iconM = 20.0;
  static const double iconL = 24.0;
  static const double iconXL = 32.0;
  static const double iconXXL = 48.0;
  static const double iconHuge = 64.0;

  // ─── SOS Button ──────────────────────────────────────────────────────────────
  static const double sosBtnSize = 180.0;
  static const double sosBtnSizeSm = 140.0;
  static const double sosPulseSize = 220.0;
  static const int sosLongPressDuration = 3; // seconds

  // ─── Animation Durations (ms) ────────────────────────────────────────────────
  static const int animFast = 150;
  static const int animNormal = 300;
  static const int animSlow = 500;
  static const int animVerySlow = 800;
  static const int pulseInterval = 1200;

  // ─── Algerian Emergency Numbers ──────────────────────────────────────────────
  static const String emergencyPolice = '17';
  static const String emergencyFire = '14';
  static const String emergencyAmbulance = '15';
  static const String emergencyCivil = '021 71 14 14';
  static const String emergencyGendarmerie = '1055';

  // ─── Map ─────────────────────────────────────────────────────────────────────
  static const double defaultLatitude = 36.7538; // Algiers
  static const double defaultLongitude = 3.0588;
  static const double defaultZoom = 14.0;
  static const double geofenceRadius = 200.0; // meters

  // ─── Storage Keys ────────────────────────────────────────────────────────────
  static const String keyUserProfile = 'user_profile';
  static const String keyMedicalCard = 'medical_card';
  static const String keyEmergencyContacts = 'emergency_contacts';
  static const String keySettings = 'app_settings';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keySelectedMode = 'selected_mode';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyPinHash = 'pin_hash';
  static const String keyLanguage = 'language';
  static const String keyTheme = 'theme';

  // ─── Secure Storage Keys ─────────────────────────────────────────────────────
  static const String secureKeyToken = 'auth_token';
  static const String secureKeyRefreshToken = 'refresh_token';
  static const String secureKeyEncryptionKey = 'encryption_key';

  // ─── Pagination ──────────────────────────────────────────────────────────────
  static const int pageSize = 20;
  static const int maxContacts = 10;
  static const int maxFamilyMembers = 20;

  // ─── File Size Limits ────────────────────────────────────────────────────────
  static const int maxImageSizeMB = 10;
  static const int maxVideoSizeMB = 100;
  static const int maxAudioSizeMB = 50;

  // ─── SOS Timeout ────────────────────────────────────────────────────────────
  static const int sosCountdownSeconds = 5;
  static const int sosRetryAttempts = 3;
  static const int locationTimeoutSeconds = 10;

  // ─── Safety Modes ────────────────────────────────────────────────────────────
  static const String modeWomen = 'women';
  static const String modeChildren = 'children';
  static const String modeElderly = 'elderly';
  static const String modeTraveler = 'traveler';
  static const String modeStudent = 'student';
  static const String modeDefault = 'default';

  // ─── Languages ───────────────────────────────────────────────────────────────
  static const String langAr = 'ar';
  static const String langFr = 'fr';
  static const String langEn = 'en';

  // ─── Supabase Tables ─────────────────────────────────────────────────────────
  static const String tableUsers = 'users';
  static const String tableProfiles = 'profiles';
  static const String tableMedicalCards = 'medical_cards';
  static const String tableEmergencyContacts = 'emergency_contacts';
  static const String tableEmergencyReports = 'emergency_reports';
  static const String tableReportMedia = 'report_media';
  static const String tableFamilyGroups = 'family_groups';
  static const String tableFamilyMembers = 'family_members';
  static const String tableLiveLocations = 'live_locations';
  static const String tableSafeZones = 'safe_zones';
  static const String tableDangerZones = 'danger_zones';
  static const String tableIncidentReports = 'incident_reports';
  static const String tableNotifications = 'notifications';
  static const String tableSosEvents = 'sos_events';
  static const String tableActivityLogs = 'activity_logs';
  static const String tableDeviceTokens = 'device_tokens';
  static const String tableSettings = 'settings';
  static const String tableAuditLogs = 'audit_logs';
}
