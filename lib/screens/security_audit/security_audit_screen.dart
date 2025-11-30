import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/services/password_audit_service.dart';
import '../../models/password_entry.dart';
import '../../providers/vault_provider.dart';
import '../view_password/view_password_screen.dart';

class SecurityAuditScreen extends StatefulWidget {
  const SecurityAuditScreen({super.key});

  @override
  State<SecurityAuditScreen> createState() => _SecurityAuditScreenState();
}

class _SecurityAuditScreenState extends State<SecurityAuditScreen> {
  final _auditService = PasswordAuditService();
  PasswordAuditResult? _auditResult;

  @override
  void initState() {
    super.initState();
    _runAudit();
  }

  void _runAudit() {
    final entries = context.read<VaultProvider>().allEntries;
    setState(() {
      _auditResult = _auditService.auditPasswords(entries);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Audit'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _runAudit,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _auditResult == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Score card
                  _buildScoreCard(context),
                  const SizedBox(height: 24),

                  // Summary stats
                  _buildSummaryRow(context),
                  const SizedBox(height: 24),

                  // Issues
                  if (_auditResult!.weakPasswords.isNotEmpty) ...[
                    _buildIssueSection(
                      context,
                      title: 'Weak Passwords',
                      subtitle: 'These passwords need to be stronger',
                      icon: Icons.warning_amber_rounded,
                      color: AppTheme.strengthWeak,
                      entries: _auditResult!.weakPasswords,
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_auditResult!.reusedPasswords.isNotEmpty) ...[
                    _buildIssueSection(
                      context,
                      title: 'Reused Passwords',
                      subtitle: 'Using the same password is risky',
                      icon: Icons.content_copy_rounded,
                      color: AppTheme.strengthFair,
                      entries: _auditResult!.reusedPasswords,
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_auditResult!.oldPasswords.isNotEmpty) ...[
                    _buildIssueSection(
                      context,
                      title: 'Old Passwords',
                      subtitle: 'Not updated in over 90 days',
                      icon: Icons.schedule_rounded,
                      color: Colors.orange,
                      entries: _auditResult!.oldPasswords,
                    ),
                  ],

                  if (_auditResult!.issuesCount == 0)
                    _buildAllGoodCard(context),

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildScoreCard(BuildContext context) {
    final score = _auditResult!.overallScore;
    final grade = _auditResult!.scoreGrade;
    
    Color scoreColor;
    if (score >= 80) {
      scoreColor = AppTheme.strengthStrong;
    } else if (score >= 60) {
      scoreColor = AppTheme.strengthGood;
    } else if (score >= 40) {
      scoreColor = AppTheme.strengthFair;
    } else {
      scoreColor = AppTheme.strengthWeak;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scoreColor.withOpacity(0.8),
            scoreColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: scoreColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                grade,
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  '${score.round()}%',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _getScoreMessage(score),
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getScoreMessage(double score) {
    if (score >= 90) return 'Excellent! Your passwords are very secure.';
    if (score >= 80) return 'Great job! Minor improvements possible.';
    if (score >= 70) return 'Good, but some passwords need attention.';
    if (score >= 60) return 'Fair. Consider updating weak passwords.';
    if (score >= 50) return 'Needs work. Multiple security issues found.';
    return 'Critical! Immediate action required.';
  }

  Widget _buildSummaryRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            label: 'Total',
            value: '${_auditResult!.totalPasswords}',
            icon: Icons.key_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            label: 'Strong',
            value: '${_auditResult!.strongPasswords}',
            icon: Icons.shield_rounded,
            color: AppTheme.strengthStrong,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            label: 'Issues',
            value: '${_auditResult!.issuesCount}',
            icon: Icons.warning_rounded,
            color: _auditResult!.issuesCount > 0 
                ? AppTheme.strengthWeak 
                : AppTheme.strengthStrong,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssueSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<PasswordEntry> entries,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title (${entries.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...entries.take(5).map((entry) => _buildEntryTile(context, entry, color)),
        if (entries.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+ ${entries.length - 5} more',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEntryTile(BuildContext context, PasswordEntry entry, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ViewPasswordScreen(entry: entry),
            ),
          ).then((_) => _runAudit());
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accentColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    entry.avatarLetter,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      entry.username,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllGoodCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.strengthStrong.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.strengthStrong.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.strengthStrong.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.strengthStrong,
              size: 48,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'All Clear!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.strengthStrong,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No security issues found. Keep up the good work!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
