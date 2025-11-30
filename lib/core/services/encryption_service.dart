import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  Uint8List? _masterKey;

  /// Set the master key for encryption/decryption
  void setMasterKey(Uint8List key) {
    _masterKey = key;
  }

  /// Check if master key is set
  bool get hasMasterKey => _masterKey != null;

  /// Clear the master key from memory
  void clearMasterKey() {
    if (_masterKey != null) {
      // Overwrite the key in memory before clearing
      for (int i = 0; i < _masterKey!.length; i++) {
        _masterKey![i] = 0;
      }
      _masterKey = null;
    }
  }

  /// Generate a cryptographically secure 256-bit random key
  static Uint8List generateKey() {
    final secureRandom = FortunaRandom();
    final seedSource = Random.secure();
    final seeds = List<int>.generate(32, (_) => seedSource.nextInt(256));
    secureRandom.seed(KeyParameter(Uint8List.fromList(seeds)));
    
    return secureRandom.nextBytes(32); // 256 bits
  }

  /// Generate a random 96-bit nonce for AES-GCM
  static Uint8List generateNonce() {
    final secureRandom = FortunaRandom();
    final seedSource = Random.secure();
    final seeds = List<int>.generate(32, (_) => seedSource.nextInt(256));
    secureRandom.seed(KeyParameter(Uint8List.fromList(seeds)));
    
    return secureRandom.nextBytes(12); // 96 bits
  }

  /// Generate a random salt for password hashing
  static Uint8List generateSalt() {
    final secureRandom = FortunaRandom();
    final seedSource = Random.secure();
    final seeds = List<int>.generate(32, (_) => seedSource.nextInt(256));
    secureRandom.seed(KeyParameter(Uint8List.fromList(seeds)));
    
    return secureRandom.nextBytes(32);
  }

  /// Derive a key from password using PBKDF2
  static Uint8List deriveKeyFromPassword(String password, Uint8List salt) {
    final pbkdf2 = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    // Reduced iterations for faster mobile performance while maintaining security
    pbkdf2.init(Pbkdf2Parameters(salt, 10000, 32));
    
    return pbkdf2.process(Uint8List.fromList(utf8.encode(password)));
  }

  /// Hash password for storage
  static String hashPassword(String password, Uint8List salt) {
    final key = deriveKeyFromPassword(password, salt);
    return base64Encode(key);
  }

  /// Encrypt data using AES-256-GCM
  EncryptedData encryptData(String plaintext) {
    if (_masterKey == null) {
      throw StateError('Master key not set');
    }

    final nonce = generateNonce();
    final key = encrypt.Key(_masterKey!);
    final iv = encrypt.IV(nonce);
    
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));
    final encrypted = encrypter.encrypt(plaintext, iv: iv);
    
    return EncryptedData(
      ciphertext: encrypted.base64,
      nonce: base64Encode(nonce),
      mac: '', // GCM mode includes authentication
    );
  }

  /// Decrypt data using AES-256-GCM
  String decryptData(EncryptedData encryptedData) {
    if (_masterKey == null) {
      throw StateError('Master key not set');
    }

    final key = encrypt.Key(_masterKey!);
    final nonce = base64Decode(encryptedData.nonce);
    final iv = encrypt.IV(nonce);
    
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));
    final decrypted = encrypter.decrypt64(encryptedData.ciphertext, iv: iv);
    
    return decrypted;
  }

  /// Encrypt a map of data (e.g., password entry fields)
  EncryptedData encryptMap(Map<String, dynamic> data) {
    final jsonString = jsonEncode(data);
    return encryptData(jsonString);
  }

  /// Decrypt data to a map
  Map<String, dynamic> decryptMap(EncryptedData encryptedData) {
    final jsonString = decryptData(encryptedData);
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  /// Generate a secure random password
  static String generatePassword({
    int length = 16,
    bool includeUppercase = true,
    bool includeLowercase = true,
    bool includeNumbers = true,
    bool includeSymbols = true,
  }) {
    String chars = '';
    if (includeLowercase) chars += 'abcdefghijklmnopqrstuvwxyz';
    if (includeUppercase) chars += 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    if (includeNumbers) chars += '0123456789';
    if (includeSymbols) chars += '!@#\$%^&*()_+-=[]{}|;:,.<>?';

    if (chars.isEmpty) {
      chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    }

    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Calculate password strength (0-4)
  static int calculatePasswordStrength(String password) {
    if (password.isEmpty) return 0;

    int score = 0;

    // Length checks
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (password.length >= 16) score++;

    // Character type checks
    if (password.contains(RegExp(r'[a-z]'))) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*()_+\-=\[\]{}|;:,.<>?]'))) score++;

    // Cap at 4
    if (score <= 2) return 0; // Weak
    if (score <= 4) return 1; // Medium
    if (score <= 6) return 2; // Strong
    return 3; // Very Strong
  }

  /// Get strength label
  static String getStrengthLabel(int strength) {
    switch (strength) {
      case 0:
        return 'Weak';
      case 1:
        return 'Medium';
      case 2:
        return 'Strong';
      case 3:
        return 'Very Strong';
      default:
        return 'Unknown';
    }
  }
}

/// Class to hold encrypted data components
class EncryptedData {
  final String ciphertext;
  final String nonce;
  final String mac;

  EncryptedData({
    required this.ciphertext,
    required this.nonce,
    required this.mac,
  });

  Map<String, dynamic> toMap() {
    return {
      'ciphertext': ciphertext,
      'nonce': nonce,
      'mac': mac,
    };
  }

  factory EncryptedData.fromMap(Map<String, dynamic> map) {
    return EncryptedData(
      ciphertext: map['ciphertext'] as String,
      nonce: map['nonce'] as String,
      mac: map['mac'] as String? ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());
  
  factory EncryptedData.fromJson(String json) {
    return EncryptedData.fromMap(jsonDecode(json) as Map<String, dynamic>);
  }
}
