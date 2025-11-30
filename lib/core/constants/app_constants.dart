// App Constants
class AppConstants {
  // App Info
  static const String appName = 'VaultLock';
  static const String appVersion = '2.0.0';

  // Security
  static const int clipboardClearSeconds = 30;
  static const int autoLockMinutesDefault = 5;
  static const int keySize = 256;
  static const int nonceSize = 12; // 96 bits for AES-GCM
  static const int pbkdf2Iterations = 10000; // Balanced security/speed

  // Database
  static const String databaseName = 'vaultlock.db';
  static const int databaseVersion = 2; // Updated for favorites

  // Secure Storage Keys
  static const String masterKeyStorageKey = 'master_encryption_key';
  static const String masterPasswordHashKey = 'master_password_hash';
  static const String biometricsEnabledKey = 'biometrics_enabled';
  static const String autoLockMinutesKey = 'auto_lock_minutes';
  static const String isFirstLaunchKey = 'is_first_launch';
  static const String saltKey = 'password_salt';

  // Categories
  static const List<String> categories = [
    'All',
    'Favorites',
    'Social',
    'Finance',
    'Work',
    'Shopping',
    'Entertainment',
    'Other',
  ];
}
