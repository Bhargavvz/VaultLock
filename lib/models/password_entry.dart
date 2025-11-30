import 'package:uuid/uuid.dart';

class PasswordEntry {
  final String id;
  final String title;
  final String username;
  final String password;
  final String notes;
  final String url;
  final String category;
  final String? iconName;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  PasswordEntry({
    String? id,
    required this.title,
    required this.username,
    required this.password,
    this.notes = '',
    this.url = '',
    required this.category,
    this.iconName,
    this.isFavorite = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  PasswordEntry copyWith({
    String? id,
    String? title,
    String? username,
    String? password,
    String? notes,
    String? url,
    String? category,
    String? iconName,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PasswordEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      username: username ?? this.username,
      password: password ?? this.password,
      notes: notes ?? this.notes,
      url: url ?? this.url,
      category: category ?? this.category,
      iconName: iconName ?? this.iconName,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'username': username,
      'password': password,
      'notes': notes,
      'url': url,
      'category': category,
      'iconName': iconName,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PasswordEntry.fromMap(Map<String, dynamic> map) {
    return PasswordEntry(
      id: map['id'] as String,
      title: map['title'] as String,
      username: map['username'] as String? ?? '',
      password: map['password'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      url: map['url'] as String? ?? '',
      category: map['category'] as String,
      iconName: map['iconName'] as String?,
      isFavorite: map['isFavorite'] == true || map['isFavorite'] == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  /// Get password strength score (0-100)
  int get passwordStrength {
    int score = 0;
    if (password.length >= 8) score += 20;
    if (password.length >= 12) score += 10;
    if (password.length >= 16) score += 10;
    if (password.contains(RegExp(r'[A-Z]'))) score += 15;
    if (password.contains(RegExp(r'[a-z]'))) score += 15;
    if (password.contains(RegExp(r'[0-9]'))) score += 15;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score += 15;
    return score.clamp(0, 100);
  }

  /// Check if password is weak
  bool get isWeakPassword => passwordStrength < 50;

  /// Check if password is medium strength
  bool get isMediumPassword => passwordStrength >= 50 && passwordStrength < 75;

  /// Check if password is strong
  bool get isStrongPassword => passwordStrength >= 75;

  /// Get masked username for display
  String get maskedUsername {
    if (username.isEmpty) return '';
    if (username.length <= 4) return '****';
    return '${username.substring(0, 2)}${'*' * (username.length - 4)}${username.substring(username.length - 2)}';
  }

  /// Get the first letter for avatar
  String get avatarLetter {
    return title.isNotEmpty ? title[0].toUpperCase() : '?';
  }
}
