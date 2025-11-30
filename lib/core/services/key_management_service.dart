import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import 'encryption_service.dart';

class KeyManagementService {
  static final KeyManagementService _instance = KeyManagementService._internal();
  factory KeyManagementService() => _instance;
  KeyManagementService._internal();

  // Configure secure storage with proper Android options
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  final EncryptionService _encryptionService = EncryptionService();

  /// Check if this is the first launch (no master key exists)
  Future<bool> isFirstLaunch() async {
    try {
      final masterKey = await _secureStorage.read(key: AppConstants.masterKeyStorageKey);
      return masterKey == null;
    } catch (e) {
      debugPrint('Error checking first launch: $e');
      return true;
    }
  }

  /// Initialize the master key on first launch
  Future<void> initializeMasterKey(String masterPassword) async {
    try {
      // Generate random salt
      final salt = EncryptionService.generateSalt();
      
      // Store salt
      await _secureStorage.write(
        key: AppConstants.saltKey,
        value: base64Encode(salt),
      );

      // Hash the master password for verification
      final passwordHash = EncryptionService.hashPassword(masterPassword, salt);
      await _secureStorage.write(
        key: AppConstants.masterPasswordHashKey,
        value: passwordHash,
      );

      // Generate the master encryption key
      final masterKey = EncryptionService.generateKey();
      
      // Encrypt the master key with the derived key from password
      final derivedKey = EncryptionService.deriveKeyFromPassword(masterPassword, salt);
      
      // Use the derived key to encrypt the master key
      final tempEncryptionService = EncryptionService();
      tempEncryptionService.setMasterKey(derivedKey);
      final encryptedMasterKey = tempEncryptionService.encryptData(base64Encode(masterKey));
      tempEncryptionService.clearMasterKey();
      
      // Store encrypted master key
      await _secureStorage.write(
        key: AppConstants.masterKeyStorageKey,
        value: encryptedMasterKey.toJson(),
      );

      // Set first launch flag
      await _secureStorage.write(
        key: AppConstants.isFirstLaunchKey,
        value: 'false',
      );

      // Set the master key in encryption service for immediate use
      _encryptionService.setMasterKey(masterKey);
    } catch (e) {
      debugPrint('Error initializing master key: $e');
      rethrow;
    }
  }

  /// Verify master password and unlock vault
  Future<bool> unlockVault(String masterPassword) async {
    try {
      // Get salt
      final saltString = await _secureStorage.read(key: AppConstants.saltKey);
      if (saltString == null) return false;
      final salt = base64Decode(saltString);

      // Verify password hash
      final storedHash = await _secureStorage.read(key: AppConstants.masterPasswordHashKey);
      if (storedHash == null) return false;

      final inputHash = EncryptionService.hashPassword(masterPassword, salt);
      if (inputHash != storedHash) return false;

      // Decrypt and load master key
      final encryptedKeyJson = await _secureStorage.read(key: AppConstants.masterKeyStorageKey);
      if (encryptedKeyJson == null) return false;

      final encryptedKey = EncryptedData.fromJson(encryptedKeyJson);
      final derivedKey = EncryptionService.deriveKeyFromPassword(masterPassword, salt);

      final tempEncryptionService = EncryptionService();
      tempEncryptionService.setMasterKey(derivedKey);
      final masterKeyBase64 = tempEncryptionService.decryptData(encryptedKey);
      tempEncryptionService.clearMasterKey();

      final masterKey = base64Decode(masterKeyBase64);
      _encryptionService.setMasterKey(Uint8List.fromList(masterKey));

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Change master password
  Future<bool> changeMasterPassword(String currentPassword, String newPassword) async {
    try {
      // First verify current password
      if (!await unlockVault(currentPassword)) {
        return false;
      }

      // Get current master key
      final saltString = await _secureStorage.read(key: AppConstants.saltKey);
      if (saltString == null) return false;
      final oldSalt = base64Decode(saltString);

      final encryptedKeyJson = await _secureStorage.read(key: AppConstants.masterKeyStorageKey);
      if (encryptedKeyJson == null) return false;

      final encryptedKey = EncryptedData.fromJson(encryptedKeyJson);
      final derivedKey = EncryptionService.deriveKeyFromPassword(currentPassword, oldSalt);

      final tempEncryptionService = EncryptionService();
      tempEncryptionService.setMasterKey(derivedKey);
      final masterKeyBase64 = tempEncryptionService.decryptData(encryptedKey);
      tempEncryptionService.clearMasterKey();

      final masterKey = base64Decode(masterKeyBase64);

      // Generate new salt
      final newSalt = EncryptionService.generateSalt();
      await _secureStorage.write(
        key: AppConstants.saltKey,
        value: base64Encode(newSalt),
      );

      // Hash new password
      final newPasswordHash = EncryptionService.hashPassword(newPassword, newSalt);
      await _secureStorage.write(
        key: AppConstants.masterPasswordHashKey,
        value: newPasswordHash,
      );

      // Re-encrypt master key with new password
      final newDerivedKey = EncryptionService.deriveKeyFromPassword(newPassword, newSalt);
      final newTempEncryptionService = EncryptionService();
      newTempEncryptionService.setMasterKey(newDerivedKey);
      final newEncryptedMasterKey = newTempEncryptionService.encryptData(base64Encode(masterKey));
      newTempEncryptionService.clearMasterKey();

      await _secureStorage.write(
        key: AppConstants.masterKeyStorageKey,
        value: newEncryptedMasterKey.toJson(),
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Lock the vault (clear master key from memory)
  void lockVault() {
    _encryptionService.clearMasterKey();
  }

  /// Check if vault is unlocked
  bool isVaultUnlocked() {
    return _encryptionService.hasMasterKey;
  }

  /// Get biometrics enabled setting
  Future<bool> isBiometricsEnabled() async {
    final value = await _secureStorage.read(key: AppConstants.biometricsEnabledKey);
    return value == 'true';
  }

  /// Set biometrics enabled setting
  Future<void> setBiometricsEnabled(bool enabled) async {
    await _secureStorage.write(
      key: AppConstants.biometricsEnabledKey,
      value: enabled.toString(),
    );
  }

  /// Get auto-lock minutes
  Future<int> getAutoLockMinutes() async {
    final value = await _secureStorage.read(key: AppConstants.autoLockMinutesKey);
    return int.tryParse(value ?? '') ?? AppConstants.autoLockMinutesDefault;
  }

  /// Set auto-lock minutes
  Future<void> setAutoLockMinutes(int minutes) async {
    await _secureStorage.write(
      key: AppConstants.autoLockMinutesKey,
      value: minutes.toString(),
    );
  }

  /// Export vault data (encrypted with provided password)
  Future<String> exportVault(String exportPassword, String vaultData) async {
    final salt = EncryptionService.generateSalt();
    final derivedKey = EncryptionService.deriveKeyFromPassword(exportPassword, salt);

    final tempEncryptionService = EncryptionService();
    tempEncryptionService.setMasterKey(derivedKey);
    final encrypted = tempEncryptionService.encryptData(vaultData);
    tempEncryptionService.clearMasterKey();

    final exportData = {
      'salt': base64Encode(salt),
      'data': encrypted.toMap(),
      'version': AppConstants.appVersion,
    };

    return jsonEncode(exportData);
  }

  /// Import vault data
  Future<String?> importVault(String exportedData, String exportPassword) async {
    try {
      final data = jsonDecode(exportedData) as Map<String, dynamic>;
      final salt = base64Decode(data['salt'] as String);
      final encrypted = EncryptedData.fromMap(data['data'] as Map<String, dynamic>);

      final derivedKey = EncryptionService.deriveKeyFromPassword(exportPassword, salt);

      final tempEncryptionService = EncryptionService();
      tempEncryptionService.setMasterKey(derivedKey);
      final decrypted = tempEncryptionService.decryptData(encrypted);
      tempEncryptionService.clearMasterKey();

      return decrypted;
    } catch (e) {
      return null;
    }
  }
}
