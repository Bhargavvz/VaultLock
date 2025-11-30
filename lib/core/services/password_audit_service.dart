import '../../models/password_entry.dart';

class PasswordAuditResult {
  final List<PasswordEntry> weakPasswords;
  final List<PasswordEntry> reusedPasswords;
  final List<PasswordEntry> oldPasswords;
  final int totalPasswords;
  final int strongPasswords;
  final int mediumPasswords;
  final double overallScore;

  PasswordAuditResult({
    required this.weakPasswords,
    required this.reusedPasswords,
    required this.oldPasswords,
    required this.totalPasswords,
    required this.strongPasswords,
    required this.mediumPasswords,
    required this.overallScore,
  });

  int get weakCount => weakPasswords.length;
  int get reusedCount => reusedPasswords.length;
  int get oldCount => oldPasswords.length;
  int get issuesCount => weakCount + reusedCount + oldCount;
  
  String get scoreGrade {
    if (overallScore >= 90) return 'A+';
    if (overallScore >= 80) return 'A';
    if (overallScore >= 70) return 'B';
    if (overallScore >= 60) return 'C';
    if (overallScore >= 50) return 'D';
    return 'F';
  }
}

class PasswordAuditService {
  static final PasswordAuditService _instance = PasswordAuditService._internal();
  factory PasswordAuditService() => _instance;
  PasswordAuditService._internal();

  /// Perform a full audit of all passwords
  PasswordAuditResult auditPasswords(List<PasswordEntry> entries) {
    if (entries.isEmpty) {
      return PasswordAuditResult(
        weakPasswords: [],
        reusedPasswords: [],
        oldPasswords: [],
        totalPasswords: 0,
        strongPasswords: 0,
        mediumPasswords: 0,
        overallScore: 100,
      );
    }

    // Find weak passwords
    final weakPasswords = entries.where((e) => e.isWeakPassword).toList();
    
    // Find reused passwords
    final reusedPasswords = _findReusedPasswords(entries);
    
    // Find old passwords (not updated in 90 days)
    final oldPasswords = _findOldPasswords(entries);
    
    // Count by strength
    final strongPasswords = entries.where((e) => e.isStrongPassword).length;
    final mediumPasswords = entries.where((e) => e.isMediumPassword).length;
    
    // Calculate overall score
    final overallScore = _calculateOverallScore(
      entries,
      weakPasswords.length,
      reusedPasswords.length,
      oldPasswords.length,
    );

    return PasswordAuditResult(
      weakPasswords: weakPasswords,
      reusedPasswords: reusedPasswords,
      oldPasswords: oldPasswords,
      totalPasswords: entries.length,
      strongPasswords: strongPasswords,
      mediumPasswords: mediumPasswords,
      overallScore: overallScore,
    );
  }

  List<PasswordEntry> _findReusedPasswords(List<PasswordEntry> entries) {
    final passwordCounts = <String, List<PasswordEntry>>{};
    
    for (final entry in entries) {
      if (entry.password.isNotEmpty) {
        passwordCounts.putIfAbsent(entry.password, () => []);
        passwordCounts[entry.password]!.add(entry);
      }
    }
    
    // Return entries that share a password with at least one other entry
    final reused = <PasswordEntry>[];
    for (final group in passwordCounts.values) {
      if (group.length > 1) {
        reused.addAll(group);
      }
    }
    
    return reused;
  }

  List<PasswordEntry> _findOldPasswords(List<PasswordEntry> entries) {
    final now = DateTime.now();
    final ninetyDaysAgo = now.subtract(const Duration(days: 90));
    
    return entries.where((e) => e.updatedAt.isBefore(ninetyDaysAgo)).toList();
  }

  double _calculateOverallScore(
    List<PasswordEntry> entries,
    int weakCount,
    int reusedCount,
    int oldCount,
  ) {
    if (entries.isEmpty) return 100;
    
    double score = 100;
    final total = entries.length;
    
    // Deduct for weak passwords (30% weight)
    score -= (weakCount / total) * 30;
    
    // Deduct for reused passwords (40% weight)
    score -= (reusedCount / total) * 40;
    
    // Deduct for old passwords (20% weight)
    score -= (oldCount / total) * 20;
    
    // Bonus for strong passwords (10% weight)
    final strongCount = entries.where((e) => e.isStrongPassword).length;
    score += (strongCount / total) * 10;
    
    return score.clamp(0, 100);
  }
}
