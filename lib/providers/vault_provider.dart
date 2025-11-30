import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/services/key_management_service.dart';
import '../core/services/database_service.dart';
import '../core/services/biometric_service.dart';
import '../core/services/clipboard_service.dart';
import '../core/constants/app_constants.dart';
import '../models/password_entry.dart';

enum AppState {
  initial,
  loading,
  locked,
  unlocked,
  onboarding,
}

class VaultProvider extends ChangeNotifier {
  final KeyManagementService _keyService = KeyManagementService();
  final DatabaseService _databaseService = DatabaseService();
  final BiometricService _biometricService = BiometricService();
  final ClipboardService _clipboardService = ClipboardService();

  AppState _appState = AppState.initial;
  List<PasswordEntry> _entries = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _biometricsEnabled = false;
  bool _biometricsAvailable = false;
  int _autoLockMinutes = AppConstants.autoLockMinutesDefault;
  Timer? _autoLockTimer;
  DateTime? _lastActivity;

  // Getters
  AppState get appState => _appState;
  List<PasswordEntry> get entries => _filteredEntries;
  List<PasswordEntry> get allEntries => _entries;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get biometricsEnabled => _biometricsEnabled;
  bool get biometricsAvailable => _biometricsAvailable;
  int get autoLockMinutes => _autoLockMinutes;
  ClipboardService get clipboardService => _clipboardService;

  /// Get favorite entries
  List<PasswordEntry> get favoriteEntries => _entries.where((e) => e.isFavorite).toList();

  List<PasswordEntry> get _filteredEntries {
    List<PasswordEntry> filtered = _entries;

    if (_selectedCategory == 'Favorites') {
      filtered = filtered.where((e) => e.isFavorite).toList();
    } else if (_selectedCategory != 'All') {
      filtered = filtered.where((e) => e.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((e) =>
          e.title.toLowerCase().contains(query) ||
          e.username.toLowerCase().contains(query)).toList();
    }

    return filtered;
  }

  /// Initialize the vault
  Future<void> initialize() async {
    _appState = AppState.loading;
    notifyListeners();

    try {
      final isFirstLaunch = await _keyService.isFirstLaunch();
      _biometricsAvailable = await _biometricService.isBiometricAvailable();
      _biometricsEnabled = await _keyService.isBiometricsEnabled();
      _autoLockMinutes = await _keyService.getAutoLockMinutes();

      if (isFirstLaunch) {
        _appState = AppState.onboarding;
      } else {
        _appState = AppState.locked;
      }
    } catch (e) {
      _appState = AppState.onboarding;
    }

    notifyListeners();
  }

  /// Set up master password (first launch)
  Future<bool> setupMasterPassword(String password) async {
    try {
      _appState = AppState.loading;
      notifyListeners();

      await _keyService.initializeMasterKey(password);
      await _loadEntries();

      _appState = AppState.unlocked;
      _startAutoLockTimer();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error setting up master password: $e');
      _appState = AppState.onboarding;
      notifyListeners();
      return false;
    }
  }

  /// Unlock vault with password
  Future<bool> unlockWithPassword(String password) async {
    try {
      _appState = AppState.loading;
      notifyListeners();

      final success = await _keyService.unlockVault(password);
      if (success) {
        await _loadEntries();
        _appState = AppState.unlocked;
        _startAutoLockTimer();
      } else {
        _appState = AppState.locked;
      }
      notifyListeners();
      return success;
    } catch (e) {
      _appState = AppState.locked;
      notifyListeners();
      return false;
    }
  }

  /// Unlock vault with biometrics
  Future<bool> unlockWithBiometrics() async {
    if (!_biometricsEnabled || !_biometricsAvailable) return false;

    try {
      final authenticated = await _biometricService.authenticate();
      if (authenticated) {
        // For biometric unlock, we need the stored session
        // This is a simplified version - in production, you'd use secure enclave
        await _loadEntries();
        _appState = AppState.unlocked;
        _startAutoLockTimer();
        notifyListeners();
        return true;
      }
    } catch (e) {
      // Biometric auth failed
    }
    return false;
  }

  /// Lock the vault
  void lockVault() {
    _keyService.lockVault();
    _entries.clear();
    _autoLockTimer?.cancel();
    _appState = AppState.locked;
    notifyListeners();
  }

  /// Load entries from database
  Future<void> _loadEntries() async {
    _entries = await _databaseService.getAllEntries();
  }

  /// Refresh entries
  Future<void> refreshEntries() async {
    await _loadEntries();
    notifyListeners();
  }

  /// Add new entry
  Future<void> addEntry(PasswordEntry entry) async {
    await _databaseService.insertEntry(entry);
    await _loadEntries();
    _resetAutoLockTimer();
    notifyListeners();
  }

  /// Update entry
  Future<void> updateEntry(PasswordEntry entry) async {
    await _databaseService.updateEntry(entry);
    await _loadEntries();
    _resetAutoLockTimer();
    notifyListeners();
  }

  /// Delete entry
  Future<void> deleteEntry(String id) async {
    await _databaseService.deleteEntry(id);
    await _loadEntries();
    _resetAutoLockTimer();
    notifyListeners();
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String id) async {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index != -1) {
      final entry = _entries[index];
      final updatedEntry = entry.copyWith(
        isFavorite: !entry.isFavorite,
      );
      await _databaseService.updateEntry(updatedEntry);
      await _loadEntries();
      _resetAutoLockTimer();
      notifyListeners();
    }
  }

  /// Set selected category
  void setCategory(String category) {
    _selectedCategory = category;
    _resetAutoLockTimer();
    notifyListeners();
  }

  /// Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    _resetAutoLockTimer();
    notifyListeners();
  }

  /// Toggle biometrics
  Future<void> toggleBiometrics(bool enabled) async {
    if (enabled && !_biometricsAvailable) return;
    
    await _keyService.setBiometricsEnabled(enabled);
    _biometricsEnabled = enabled;
    notifyListeners();
  }

  /// Set auto-lock minutes
  Future<void> setAutoLockMinutes(int minutes) async {
    await _keyService.setAutoLockMinutes(minutes);
    _autoLockMinutes = minutes;
    _resetAutoLockTimer();
    notifyListeners();
  }

  /// Change master password
  Future<bool> changeMasterPassword(String currentPassword, String newPassword) async {
    final success = await _keyService.changeMasterPassword(currentPassword, newPassword);
    return success;
  }

  /// Export vault
  Future<String> exportVault(String exportPassword) async {
    final vaultData = await _databaseService.exportAllEntries();
    return await _keyService.exportVault(exportPassword, vaultData);
  }

  /// Import vault
  Future<int> importVault(String exportedData, String exportPassword) async {
    final decryptedData = await _keyService.importVault(exportedData, exportPassword);
    if (decryptedData != null) {
      final importedCount = await _databaseService.importEntries(decryptedData);
      if (importedCount > 0) {
        await _loadEntries();
        notifyListeners();
      }
      return importedCount;
    }
    return -1; // -1 indicates decryption failure (wrong password)
  }

  /// Copy to clipboard with auto-clear
  Future<void> copyToClipboard(String text) async {
    await _clipboardService.copyToClipboard(text);
    _resetAutoLockTimer();
  }

  /// Authenticate for sensitive action
  Future<bool> authenticateForAction() async {
    if (_biometricsEnabled && _biometricsAvailable) {
      return await _biometricService.authenticateForPassword();
    }
    return true; // If biometrics not enabled, allow action
  }

  /// Auto-lock timer management
  void _startAutoLockTimer() {
    _autoLockTimer?.cancel();
    _lastActivity = DateTime.now();
    
    if (_autoLockMinutes > 0) {
      _autoLockTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
        if (_lastActivity != null) {
          final elapsed = DateTime.now().difference(_lastActivity!).inMinutes;
          if (elapsed >= _autoLockMinutes) {
            lockVault();
          }
        }
      });
    }
  }

  void _resetAutoLockTimer() {
    _lastActivity = DateTime.now();
  }

  /// Record activity (call on user interactions)
  void recordActivity() {
    _resetAutoLockTimer();
  }

  /// Get entry count
  int get entryCount => _entries.length;

  /// Get biometric type string
  Future<String> getBiometricTypeString() async {
    return await _biometricService.getBiometricTypeString();
  }

  @override
  void dispose() {
    _autoLockTimer?.cancel();
    _clipboardService.dispose();
    super.dispose();
  }
}
