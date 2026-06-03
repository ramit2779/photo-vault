import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/vault.dart';
import '../../providers/app_providers.dart';
import '../../providers/gallery_providers.dart';
// ignore_for_file: use_build_context_synchronously

class SecretSettingsScreen extends ConsumerStatefulWidget {
  const SecretSettingsScreen({super.key});
  @override
  ConsumerState<SecretSettingsScreen> createState() =>
      _SecretSettingsScreenState();
}

class _SecretSettingsScreenState extends ConsumerState<SecretSettingsScreen> {
  bool _resetting = false;

  @override
  Widget build(BuildContext context) {
    // Guard: only accessible when the REAL vault is active.
    // A decoy session must never reach this screen.
    final session = ref.watch(vaultSessionProvider);
    if (session != VaultType.real) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/home');
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Advanced'),
      ),
      body: _resetting
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white38))
          : ListView(
              children: [
                _sectionHeader('Security'),
                ListTile(
                  leading: const Icon(Icons.pin_outlined,
                      color: Colors.white54),
                  title: const Text('Change PIN',
                      style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Update your private PIN',
                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      color: Colors.white24, size: 14),
                  onTap: () => context.push('/settings/change-pin'),
                ),
                const Divider(
                    color: Colors.white12,
                    indent: 16,
                    endIndent: 16,
                    height: 1),
                _sectionHeader('Data'),
                ListTile(
                  leading: const Icon(Icons.delete_outline,
                      color: Colors.redAccent),
                  title: const Text('Reset private data',
                      style: TextStyle(color: Colors.redAccent)),
                  subtitle: const Text(
                    'Permanently delete all private photos and videos',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  onTap: _confirmReset,
                ),
              ],
            ),
    );
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Reset private data?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'This permanently deletes all private photos and videos. '
          'This action cannot be undone.',
          style: TextStyle(color: Colors.white60, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete everything',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _doReset();
  }

  Future<void> _doReset() async {
    setState(() => _resetting = true);
    final repo = await ref.read(photoRepositoryProvider.future);
    final media = ref.read(mediaServiceProvider);
    final storage = ref.read(secureStorageProvider);

    // Step 1: delete encrypted files first (best-effort).
    // Orphaned ciphertext without the key is unrecoverable — acceptable outcome.
    try {
      final photos = await repo.getByVault(VaultType.real);
      for (final ph in photos) {
        try { await media.deleteFile(ph.encryptedPath); } catch (_) {}
        if (ph.encryptedThumbnailPath.isNotEmpty &&
            ph.encryptedThumbnailPath != ph.encryptedPath) {
          try { await media.deleteFile(ph.encryptedThumbnailPath); } catch (_) {}
        }
      }
      // Step 2: purge Isar records.
      for (final ph in photos) {
        try { await repo.delete(ph.id); } catch (_) {}
      }
    } finally {
      // Step 3: revoke credentials — point of no return.
      // Runs even if file/record IO partially failed.
      try { await storage.delete(AppConstants.pinRealKey); } catch (_) {}
      try { await storage.delete(AppConstants.vaultKeyReal); } catch (_) {}
    }

    ref.read(vaultSessionProvider.notifier).lock();
    if (mounted) context.go('/home');
  }

  Widget _sectionHeader(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
