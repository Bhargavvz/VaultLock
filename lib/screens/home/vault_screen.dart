import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/vault_provider.dart';
import '../../widgets/password_entry_card.dart';
import '../../widgets/category_chips.dart';
import '../../widgets/clipboard_countdown.dart';
import '../add_edit/add_edit_password_screen.dart';
import '../view_password/view_password_screen.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  int _clipboardCountdown = 0;

  @override
  void initState() {
    super.initState();
    final provider = context.read<VaultProvider>();
    provider.clipboardService.countdownStream.listen((seconds) {
      if (mounted) {
        setState(() => _clipboardCountdown = seconds);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Vault',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Consumer<VaultProvider>(
                        builder: (context, provider, _) {
                          return Text(
                            '${provider.entryCount} passwords stored',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  if (_clipboardCountdown > 0)
                    ClipboardCountdown(secondsRemaining: _clipboardCountdown),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Category Filters
            Consumer<VaultProvider>(
              builder: (context, provider, _) {
                return CategoryChips(
                  selectedCategory: provider.selectedCategory,
                  onCategorySelected: (category) {
                    provider.setCategory(category);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            // Password List
            Expanded(
              child: Consumer<VaultProvider>(
                builder: (context, provider, _) {
                  final entries = provider.entries;

                  if (entries.isEmpty) {
                    return _buildEmptyState(context);
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return PasswordEntryCard(
                        entry: entry,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViewPasswordScreen(entry: entry),
                            ),
                          );
                        },
                        onFavoriteToggle: () {
                          provider.toggleFavorite(entry.id);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditPasswordScreen(),
            ),
          );
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.folder_open_rounded,
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No passwords yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first password',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
