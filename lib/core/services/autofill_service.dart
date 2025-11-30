import 'package:flutter/services.dart';
import '../../models/password_entry.dart';

/// Service to handle Android Autofill integration
/// Note: Full autofill requires native Android implementation
/// This service provides the foundation for autofill suggestions
class AutofillService {
  static final AutofillService _instance = AutofillService._internal();
  factory AutofillService() => _instance;
  AutofillService._internal();

  /// Check if autofill service is supported
  Future<bool> isAutofillSupported() async {
    // Autofill is supported on Android 8.0+ (API 26+)
    // For now, return true as we're targeting modern Android
    return true;
  }

  /// Check if this app is set as the autofill provider
  Future<bool> isAutofillEnabled() async {
    // This would require platform channel to check
    // For now, return false as placeholder
    return false;
  }

  /// Request to be set as autofill provider
  Future<void> requestAutofillPermission() async {
    // This would open Android settings to select autofill provider
    // Requires native implementation via platform channel
    const channel = MethodChannel('com.vaultlock.app/autofill');
    try {
      await channel.invokeMethod('openAutofillSettings');
    } on PlatformException catch (_) {
      // Handle platform exception
    }
  }

  /// Get autofill suggestions for a given URL
  List<PasswordEntry> getSuggestionsForUrl(String url, List<PasswordEntry> entries) {
    if (url.isEmpty) return [];
    
    final normalizedUrl = _normalizeUrl(url);
    
    return entries.where((entry) {
      if (entry.url.isEmpty) return false;
      final entryUrl = _normalizeUrl(entry.url);
      return entryUrl.contains(normalizedUrl) || normalizedUrl.contains(entryUrl);
    }).toList();
  }

  /// Get autofill suggestions for a given app package name
  List<PasswordEntry> getSuggestionsForApp(String packageName, List<PasswordEntry> entries) {
    if (packageName.isEmpty) return [];
    
    // Extract app name from package (e.g., com.netflix.app -> netflix)
    final parts = packageName.split('.');
    final appName = parts.length > 1 ? parts[parts.length - 2] : parts[0];
    
    return entries.where((entry) {
      final titleLower = entry.title.toLowerCase();
      final urlLower = entry.url.toLowerCase();
      return titleLower.contains(appName.toLowerCase()) ||
             urlLower.contains(appName.toLowerCase());
    }).toList();
  }

  /// Normalize URL for comparison
  String _normalizeUrl(String url) {
    var normalized = url.toLowerCase().trim();
    
    // Remove protocol
    normalized = normalized.replaceAll(RegExp(r'^https?://'), '');
    
    // Remove www.
    normalized = normalized.replaceAll(RegExp(r'^www\.'), '');
    
    // Remove trailing slash
    if (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    
    // Extract domain only
    final slashIndex = normalized.indexOf('/');
    if (slashIndex != -1) {
      normalized = normalized.substring(0, slashIndex);
    }
    
    return normalized;
  }

  /// Format entry for autofill display
  Map<String, String> formatForAutofill(PasswordEntry entry) {
    return {
      'id': entry.id,
      'title': entry.title,
      'username': entry.username,
      'password': entry.password,
      'url': entry.url,
    };
  }
}
