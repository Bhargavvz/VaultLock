import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../models/password_entry.dart';
import '../../providers/vault_provider.dart';
import '../../widgets/clipboard_countdown.dart';
import '../add_edit/add_edit_password_screen.dart';

class ViewPasswordScreen extends StatefulWidget {
  final PasswordEntry entry;

  const ViewPasswordScreen({super.key, required this.entry});

  @override
  State<ViewPasswordScreen> createState() => _ViewPasswordScreenState();
}

class _ViewPasswordScreenState extends State<ViewPasswordScreen> {
  bool _passwordRevealed = false;
  int _clipboardCountdown = 0;
  late PasswordEntry _currentEntry;

  @override
  void initState() {
    super.initState();
    _currentEntry = widget.entry;
    final provider = context.read<VaultProvider>();
    provider.clipboardService.countdownStream.listen((seconds) {
      if (mounted) {
        setState(() => _clipboardCountdown = seconds);
      }
    });
  }

  Future<void> _revealPassword() async {
    final provider = context.read<VaultProvider>();
    final authenticated = await provider.authenticateForAction();
    
    if (authenticated && mounted) {
      setState(() => _passwordRevealed = true);
    }
  }

  Future<void> _copyToClipboard(String text, String label) async {
    final provider = context.read<VaultProvider>();
    
    // Require auth for password copy
    if (label == 'Password') {
      final authenticated = await provider.authenticateForAction();
      if (!authenticated) return;
    }

    await provider.copyToClipboard(text);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label copied to clipboard'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteEntry() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Password'),
        content: Text('Are you sure you want to delete "${_currentEntry.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.strengthWeak,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<VaultProvider>().deleteEntry(_currentEntry.id);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password deleted'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _editEntry() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditPasswordScreen(entry: _currentEntry),
      ),
    );

    if (result == true && mounted) {
      // Refresh entry data
      await context.read<VaultProvider>().refreshEntries();
      final entries = context.read<VaultProvider>().allEntries;
      final updatedEntry = entries.firstWhere(
        (e) => e.id == _currentEntry.id,
        orElse: () => _currentEntry,
      );
      setState(() => _currentEntry = updatedEntry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryColor = AppTheme.categoryColors[_currentEntry.category] ??
        (isDark ? AppTheme.darkPrimary : AppTheme.lightPrimary);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _currentEntry.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: _currentEntry.isFavorite ? Colors.amber[600] : null,
            ),
            onPressed: () async {
              await context.read<VaultProvider>().toggleFavorite(_currentEntry.id);
              // Refresh entry data
              final entries = context.read<VaultProvider>().allEntries;
              final updatedEntry = entries.firstWhere(
                (e) => e.id == _currentEntry.id,
                orElse: () => _currentEntry,
              );
              setState(() => _currentEntry = updatedEntry);
            },
            tooltip: _currentEntry.isFavorite ? 'Remove from favorites' : 'Add to favorites',
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editEntry,
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _deleteEntry,
            tooltip: 'Delete',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and title
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      _currentEntry.avatarLetter,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: categoryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentEntry.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _currentEntry.category,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: categoryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_clipboardCountdown > 0) ...[
              const SizedBox(height: 8),
              ClipboardCountdown(secondsRemaining: _clipboardCountdown),
            ],
            const SizedBox(height: 32),

            // URL field
            if (_currentEntry.url.isNotEmpty) ...[
              _buildDetailCard(
                context,
                label: 'Website',
                value: _currentEntry.url,
                icon: Icons.link_rounded,
                onCopy: () => _copyToClipboard(_currentEntry.url, 'URL'),
              ),
              const SizedBox(height: 16),
            ],

            // Username field
            _buildDetailCard(
              context,
              label: 'Username / Email',
              value: _currentEntry.username.isNotEmpty 
                  ? _currentEntry.username 
                  : 'Not set',
              icon: Icons.person_outline_rounded,
              onCopy: _currentEntry.username.isNotEmpty
                  ? () => _copyToClipboard(_currentEntry.username, 'Username')
                  : null,
            ),
            const SizedBox(height: 16),

            // Password field
            _buildPasswordCard(context),
            const SizedBox(height: 16),

            // Notes field
            if (_currentEntry.notes.isNotEmpty) ...[
              _buildDetailCard(
                context,
                label: 'Notes',
                value: _currentEntry.notes,
                icon: Icons.notes_rounded,
                isMultiline: true,
              ),
              const SizedBox(height: 16),
            ],

            // Metadata
            const SizedBox(height: 8),
            _buildMetadata(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    VoidCallback? onCopy,
    bool isMultiline = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const Spacer(),
              if (onCopy != null)
                IconButton(
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: onCopy,
                  tooltip: 'Copy',
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            maxLines: isMultiline ? null : 1,
            overflow: isMultiline ? null : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(width: 8),
              Text(
                'Password',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  _passwordRevealed ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () {
                  if (_passwordRevealed) {
                    setState(() => _passwordRevealed = false);
                  } else {
                    _revealPassword();
                  }
                },
                tooltip: _passwordRevealed ? 'Hide' : 'Reveal',
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                icon: Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () => _copyToClipboard(_currentEntry.password, 'Password'),
                tooltip: 'Copy',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _passwordRevealed
                ? _currentEntry.password
                : '•' * _currentEntry.password.length.clamp(8, 24),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
              fontFamily: _passwordRevealed ? null : 'monospace',
              letterSpacing: _passwordRevealed ? null : 2,
            ),
          ),
          if (!_passwordRevealed) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _revealPassword,
                icon: const Icon(Icons.fingerprint_rounded, size: 18),
                label: const Text('Reveal Password'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetadata(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last updated: ${_formatDate(_currentEntry.updatedAt)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Created: ${_formatDate(_currentEntry.createdAt)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
