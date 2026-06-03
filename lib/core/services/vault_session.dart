import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/vault.dart';

class VaultSession extends StateNotifier<VaultType?> {
  VaultSession() : super(null);

  Timer? _timer;
  static const _autoLockDuration = Duration(minutes: 5);

  void unlock(VaultType vault) {
    state = vault;
    _resetTimer();
  }

  void lock() {
    _timer?.cancel();
    state = null;
  }

  void keepAlive() {
    if (state != null) _resetTimer();
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(_autoLockDuration, lock);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final vaultSessionProvider = StateNotifierProvider<VaultSession, VaultType?>(
  (_) => VaultSession(),
);
