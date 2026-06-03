import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/vault.dart';
import '../../providers/app_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Secret access: 7 taps on version number within 3 seconds → /settings/secret.
  int _tapCount = 0;
  DateTime? _lastTap;

  void _onVersionTap() {
    final now = DateTime.now();
    if (_lastTap == null ||
        now.difference(_lastTap!) > const Duration(seconds: 3)) {
      _tapCount = 1;
    } else {
      _tapCount++;
    }
    _lastTap = now;

    if (_tapCount >= 7) {
      _tapCount = 0;
      _lastTap = null;
      context.push('/settings/secret');
    }
  }

  @override
  void dispose() {
    _tapCount = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vaultType = ref.watch(vaultSessionProvider);
    final biometricAsync = ref.watch(biometricEnabledProvider);

    // Both vaults share the same outer structure; real vault gets Privacy section.
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // ── Display ──────────────────────────────────────────────────
          _sectionHeader('Display'),
          _placeholderItem(
            icon: Icons.grid_view_outlined,
            title: 'Grid size',
            subtitle: '3 columns',
          ),
          _placeholderItem(
            icon: Icons.sort_outlined,
            title: 'Sort by',
            subtitle: 'Newest first',
          ),
          _placeholderItem(
            icon: Icons.dark_mode_outlined,
            title: 'Theme',
            subtitle: 'Dark',
          ),

          // ── Privacy (real vault only) ─────────────────────────────────
          if (vaultType == VaultType.real) ...[
            const Divider(
                color: Colors.white12, indent: 16, endIndent: 16, height: 1),
            _sectionHeader('Privacy'),
            _item(
              icon: Icons.shield_outlined,
              title: 'Hidden Vault PIN',
              subtitle: 'Change your visible-content PIN',
              onTap: () => context.push('/settings/decoy-pin'),
            ),
            biometricAsync.when(
              loading: () => _placeholderItem(
                icon: Icons.fingerprint,
                title: 'Biometric Lock',
                subtitle: 'Use fingerprint to unlock',
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (enabled) => SwitchListTile(
                secondary: Icon(
                  Icons.fingerprint,
                  color: enabled ? Colors.white70 : Colors.white38,
                ),
                title: const Text('Biometric Lock',
                    style: TextStyle(color: Colors.white)),
                subtitle: const Text('Use fingerprint to unlock',
                    style: TextStyle(color: Colors.white38, fontSize: 12)),
                value: enabled,
                activeThumbColor: Colors.white,
                inactiveThumbColor: Colors.white38,
                inactiveTrackColor: Colors.white12,
                onChanged: (v) async {
                  await ref
                      .read(secureStorageProvider)
                      .write(AppConstants.biometricEnabledKey, v.toString());
                  ref.invalidate(biometricEnabledProvider);
                },
              ),
            ),
          ],

          // ── Storage ───────────────────────────────────────────────────
          const Divider(
              color: Colors.white12, indent: 16, endIndent: 16, height: 1),
          _sectionHeader('Storage'),
          _placeholderItem(
            icon: Icons.storage_outlined,
            title: 'Manage storage',
            subtitle: 'View storage usage',
          ),
          _placeholderItem(
            icon: Icons.cleaning_services_outlined,
            title: 'Clear cache',
            subtitle: 'Free up temporary files',
          ),
          _placeholderItem(
            icon: Icons.cloud_upload_outlined,
            title: 'Backup',
            subtitle: 'Coming soon',
          ),

          // ── App ───────────────────────────────────────────────────────
          const Divider(
              color: Colors.white12, indent: 16, endIndent: 16, height: 1),
          _sectionHeader('App'),
          ListTile(
            leading: const Icon(Icons.lock_outline, color: Colors.white54),
            title: const Text('Lock', style: TextStyle(color: Colors.white)),
            subtitle: const Text(
              'Exit and lock the private section',
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            trailing: const Icon(Icons.arrow_forward_ios,
                color: Colors.white24, size: 14),
            onTap: () {
              ref.read(vaultSessionProvider.notifier).lock();
              context.go('/home');
            },
          ),

          // ── About ────────────────────────────────────────────────────
          const Divider(
              color: Colors.white12, indent: 16, endIndent: 16, height: 1),
          _sectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.white54),
            title: const Text('Gallery',
                style: TextStyle(color: Colors.white)),
            subtitle: const Text('Version 1.0.0',
                style: TextStyle(color: Colors.white38, fontSize: 12)),
            trailing: const Icon(Icons.arrow_forward_ios,
                color: Colors.white24, size: 14),
            // Secret: 7 taps within 3s opens advanced screen (real vault only).
            onTap: vaultType == VaultType.real ? _onVersionTap : null,
          ),
          _placeholderItem(
            icon: Icons.star_outline,
            title: 'Rate the app',
            subtitle: 'Share your feedback',
          ),
        ],
      ),
    );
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

  Widget _item({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) =>
      ListTile(
        leading: Icon(icon, color: Colors.white54),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: const TextStyle(color: Colors.white38, fontSize: 12))
            : null,
        trailing: const Icon(Icons.arrow_forward_ios,
            color: Colors.white24, size: 14),
        onTap: onTap,
      );

  // Placeholder items look real but do nothing when tapped.
  Widget _placeholderItem({
    required IconData icon,
    required String title,
    String? subtitle,
  }) =>
      ListTile(
        leading: Icon(icon, color: Colors.white54),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: const TextStyle(color: Colors.white38, fontSize: 12))
            : null,
        trailing: const Icon(Icons.arrow_forward_ios,
            color: Colors.white24, size: 14),
        onTap: () {},
      );
}
