import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';
import '../../models/password_entry.dart';
import 'encryption_service.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;
  final EncryptionService _encryptionService = EncryptionService();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE password_entries(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        encrypted_data TEXT NOT NULL,
        nonce TEXT NOT NULL,
        mac TEXT NOT NULL,
        icon_name TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }

  /// Insert a new password entry
  Future<void> insertEntry(PasswordEntry entry) async {
    final db = await database;
    
    // Encrypt the sensitive data
    final sensitiveData = {
      'username': entry.username,
      'password': entry.password,
      'notes': entry.notes,
      'url': entry.url,
    };
    
    final encrypted = _encryptionService.encryptMap(sensitiveData);
    
    await db.insert(
      'password_entries',
      {
        'id': entry.id,
        'title': entry.title,
        'category': entry.category,
        'encrypted_data': encrypted.ciphertext,
        'nonce': encrypted.nonce,
        'mac': encrypted.mac,
        'icon_name': entry.iconName,
        'created_at': entry.createdAt.millisecondsSinceEpoch,
        'updated_at': entry.updatedAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update an existing password entry
  Future<void> updateEntry(PasswordEntry entry) async {
    final db = await database;
    
    // Encrypt the sensitive data
    final sensitiveData = {
      'username': entry.username,
      'password': entry.password,
      'notes': entry.notes,
      'url': entry.url,
    };
    
    final encrypted = _encryptionService.encryptMap(sensitiveData);
    
    await db.update(
      'password_entries',
      {
        'title': entry.title,
        'category': entry.category,
        'encrypted_data': encrypted.ciphertext,
        'nonce': encrypted.nonce,
        'mac': encrypted.mac,
        'icon_name': entry.iconName,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  /// Delete a password entry
  Future<void> deleteEntry(String id) async {
    final db = await database;
    await db.delete(
      'password_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get all password entries (decrypted)
  Future<List<PasswordEntry>> getAllEntries() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'password_entries',
      orderBy: 'updated_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      final map = maps[i];
      
      // Decrypt the sensitive data
      final encrypted = EncryptedData(
        ciphertext: map['encrypted_data'] as String,
        nonce: map['nonce'] as String,
        mac: map['mac'] as String? ?? '',
      );
      
      final decrypted = _encryptionService.decryptMap(encrypted);
      
      return PasswordEntry(
        id: map['id'] as String,
        title: map['title'] as String,
        username: decrypted['username'] as String? ?? '',
        password: decrypted['password'] as String? ?? '',
        notes: decrypted['notes'] as String? ?? '',
        url: decrypted['url'] as String? ?? '',
        category: map['category'] as String,
        iconName: map['icon_name'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
    });
  }

  /// Get entries by category
  Future<List<PasswordEntry>> getEntriesByCategory(String category) async {
    if (category == 'All') {
      return getAllEntries();
    }
    
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'password_entries',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'updated_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      final map = maps[i];
      
      // Decrypt the sensitive data
      final encrypted = EncryptedData(
        ciphertext: map['encrypted_data'] as String,
        nonce: map['nonce'] as String,
        mac: map['mac'] as String? ?? '',
      );
      
      final decrypted = _encryptionService.decryptMap(encrypted);
      
      return PasswordEntry(
        id: map['id'] as String,
        title: map['title'] as String,
        username: decrypted['username'] as String? ?? '',
        password: decrypted['password'] as String? ?? '',
        notes: decrypted['notes'] as String? ?? '',
        url: decrypted['url'] as String? ?? '',
        category: map['category'] as String,
        iconName: map['icon_name'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
    });
  }

  /// Search entries by title
  Future<List<PasswordEntry>> searchEntries(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'password_entries',
      where: 'title LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'updated_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      final map = maps[i];
      
      // Decrypt the sensitive data
      final encrypted = EncryptedData(
        ciphertext: map['encrypted_data'] as String,
        nonce: map['nonce'] as String,
        mac: map['mac'] as String? ?? '',
      );
      
      final decrypted = _encryptionService.decryptMap(encrypted);
      
      return PasswordEntry(
        id: map['id'] as String,
        title: map['title'] as String,
        username: decrypted['username'] as String? ?? '',
        password: decrypted['password'] as String? ?? '',
        notes: decrypted['notes'] as String? ?? '',
        url: decrypted['url'] as String? ?? '',
        category: map['category'] as String,
        iconName: map['icon_name'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
    });
  }

  /// Get a single entry by ID
  Future<PasswordEntry?> getEntryById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'password_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isEmpty) return null;
    
    final map = maps.first;
    
    // Decrypt the sensitive data
    final encrypted = EncryptedData(
      ciphertext: map['encrypted_data'] as String,
      nonce: map['nonce'] as String,
      mac: map['mac'] as String? ?? '',
    );
    
    final decrypted = _encryptionService.decryptMap(encrypted);
    
    return PasswordEntry(
      id: map['id'] as String,
      title: map['title'] as String,
      username: decrypted['username'] as String? ?? '',
      password: decrypted['password'] as String? ?? '',
      notes: decrypted['notes'] as String? ?? '',
      url: decrypted['url'] as String? ?? '',
      category: map['category'] as String,
      iconName: map['icon_name'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  /// Export all entries as JSON (for backup)
  Future<String> exportAllEntries() async {
    final entries = await getAllEntries();
    final exportData = entries.map((e) => e.toMap()).toList();
    return jsonEncode(exportData);
  }

  /// Import entries from JSON
  Future<void> importEntries(String jsonData) async {
    final List<dynamic> data = jsonDecode(jsonData);
    for (final item in data) {
      final entry = PasswordEntry.fromMap(item as Map<String, dynamic>);
      await insertEntry(entry);
    }
  }

  /// Get total count of entries
  Future<int> getEntryCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM password_entries');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
