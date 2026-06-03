import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/vault.dart';
import '../../providers/app_providers.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});
  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen>
    with SingleTickerProviderStateMixin {
  final _auth = LocalAuthentication();

  String _pin = '';
  bool _error = false;
  bool _canBiometric = false;
  bool _submitting = false;
  bool _biometricRunning = false;

  // Throttle state (in-memory; resets on app restart)
  int _failedAttempts = 0;
  DateTime? _lockedUntil;
  Timer? _countdownTimer;
  int _lockSecondsLeft = 0;

  // Shake animation
  late final AnimationController _shakeCtrl;
  late final Animation<Offset> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _shakeAnim = TweenSequence<Offset>([
      TweenSequenceItem(
          tween: Tween(begin: Offset.zero, end: const Offset(-0.06, 0)),
          weight: 1),
      TweenSequenceItem(
          tween: Tween(
              begin: const Offset(-0.06, 0), end: const Offset(0.06, 0)),
          weight: 2),
      TweenSequenceItem(
          tween: Tween(
              begin: const Offset(0.06, 0), end: const Offset(-0.04, 0)),
          weight: 2),
      TweenSequenceItem(
          tween: Tween(
              begin: const Offset(-0.04, 0), end: const Offset(0.04, 0)),
          weight: 2),
      TweenSequenceItem(
          tween: Tween(begin: const Offset(0.04, 0), end: Offset.zero),
          weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _checkBiometric();
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ─── Throttle helpers ───────────────────────────────────────────────────────

  bool get _isThrottled =>
      _lockedUntil != null && DateTime.now().isBefore(_lockedUntil!);

  void _onFailedAttempt() {
    _failedAttempts++;
    Duration delay = Duration.zero;
    if (_failedAttempts >= 10) {
      delay = const Duration(minutes: 5);
    } else if (_failedAttempts >= 5) {
      delay = const Duration(seconds: 30);
    }

    if (delay == Duration.zero) return;

    _lockedUntil = DateTime.now().add(delay);
    _lockSecondsLeft = delay.inSeconds;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final rem = _lockedUntil!.difference(DateTime.now()).inSeconds;
      if (rem <= 0) {
        _countdownTimer?.cancel();
        setState(() { _lockedUntil = null; _lockSecondsLeft = 0; });
      } else {
        setState(() => _lockSecondsLeft = rem);
      }
    });
  }

  // ─── Biometric ──────────────────────────────────────────────────────────────

  Future<void> _checkBiometric() async {
    try {
      final enabled = await ref.read(biometricEnabledProvider.future);
      final can = await _auth.canCheckBiometrics;
      if (mounted) setState(() => _canBiometric = can && enabled);
      if (can && enabled) _tryBiometric();
    } catch (_) {}
  }

  Future<void> _tryBiometric() async {
    if (_biometricRunning) return;
    setState(() => _biometricRunning = true);
    try {
      final ok = await _auth.authenticate(localizedReason: 'Unlock Gallery');
      if (ok && mounted) _doUnlock(VaultType.real);
    } catch (_) {} finally {
      if (mounted) setState(() => _biometricRunning = false);
    }
  }

  // ─── PIN entry ──────────────────────────────────────────────────────────────

  void _onKey(String k) {
    if (_submitting || _isThrottled) return;
    if (k == 'DEL') {
      if (_pin.isNotEmpty) {
        setState(() { _pin = _pin.substring(0, _pin.length - 1); _error = false; });
      }
      return;
    }
    if (_pin.length >= AppConstants.pinLength) return;
    final next = _pin + k;
    setState(() { _pin = next; _error = false; });
    if (next.length == AppConstants.pinLength) _submit(next);
  }

  Future<void> _submit(String pin) async {
    if (_submitting || _isThrottled) return;
    setState(() => _submitting = true);

    final vault = await ref.read(unlockVaultProvider).call(pin);
    if (!mounted) return;
    setState(() => _submitting = false);

    if (vault == null) {
      _onFailedAttempt();
      setState(() { _pin = ''; _error = true; });
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _error = false);
      });
      return;
    }

    _failedAttempts = 0;
    _countdownTimer?.cancel();
    _doUnlock(vault);
  }

  void _doUnlock(VaultType vault) {
    ref.read(vaultSessionProvider.notifier).unlock(vault);
    context.go('/gallery');
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Lock icon — animates on error
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      _error ? Icons.lock_open : Icons.lock_outline,
                      key: ValueKey(_error),
                      size: 48,
                      color: _error ? Colors.redAccent : Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // PIN dots with shake
                  SlideTransition(
                    position: _shakeAnim,
                    child: _PinDots(filled: _pin.length, error: _error),
                  ),
                  const SizedBox(height: 8),
                  // Throttle message
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _isThrottled
                        ? Padding(
                            key: const ValueKey('throttle'),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'Too many attempts\nTry again in ${_lockSecondsLeft}s',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 12, height: 1.5),
                            ),
                          )
                        : const SizedBox(key: ValueKey('none'), height: 32),
                  ),
                  // PIN pad or lockout placeholder
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _isThrottled
                        ? const SizedBox(
                            key: ValueKey('locked'),
                            height: 220,
                          )
                        : _PinPad(
                            key: const ValueKey('pad'),
                            onKey: _onKey,
                            enabled: !_submitting,
                          ),
                  ),
                  // Biometric button
                  if (_canBiometric && !_isThrottled) ...[
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: _biometricRunning ? null : _tryBiometric,
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 150),
                        child: _biometricRunning
                            ? const SizedBox(
                                key: ValueKey('spin'),
                                width: 20, height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white24),
                              )
                            : const Icon(key: ValueKey('fp'),
                                Icons.fingerprint, color: Colors.white38),
                      ),
                      label: const Text('Use biometric',
                          style: TextStyle(color: Colors.white38)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Pin dots ─────────────────────────────────────────────────────────────────

class _PinDots extends StatelessWidget {
  final int filled;
  final bool error;
  const _PinDots({required this.filled, this.error = false});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          AppConstants.pinLength,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.all(8),
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: error
                  ? Colors.redAccent
                  : (i < filled ? Colors.white : Colors.white24),
            ),
          ),
        ),
      );
}

// ─── Pin pad ─────────────────────────────────────────────────────────────────

class _PinPad extends StatelessWidget {
  final void Function(String) onKey;
  final bool enabled;
  const _PinPad({required this.onKey, this.enabled = true, super.key});

  static const _keys = ['1','2','3','4','5','6','7','8','9','','0','DEL'];

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.2,
        children: _keys.map((k) {
          if (k.isEmpty) return const SizedBox();
          return TextButton(
            onPressed: enabled ? () => onKey(k) : null,
            child: Text(
              k == 'DEL' ? '⌫' : k,
              style: TextStyle(
                color: enabled ? Colors.white : Colors.white24,
                fontSize: 22,
              ),
            ),
          );
        }).toList(),
      );
}
