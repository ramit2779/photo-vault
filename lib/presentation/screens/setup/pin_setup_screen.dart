import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/app_providers.dart';
// ignore_for_file: use_build_context_synchronously

enum _Step {
  enterHidden,   // "Set your Hidden Vault PIN"
  confirmHidden, // "Confirm Hidden Vault PIN"
  enterPrivate,  // "Set a second PIN"
  confirmPrivate // "Confirm PIN"
}

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});
  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  _Step _step = _Step.enterHidden;
  String _pin = '';
  String _hiddenPin = '';  // decoy vault PIN (user-visible: "Hidden Vault PIN")
  String _privatePin = ''; // real vault PIN  (user-visible: "second PIN")
  bool _error = false;
  String _errorMsg = '';
  bool _saving = false;

  String get _label => switch (_step) {
        _Step.enterHidden   => 'Set your Hidden Vault PIN',
        _Step.confirmHidden => 'Confirm Hidden Vault PIN',
        _Step.enterPrivate  => 'Set a second PIN',
        _Step.confirmPrivate => 'Confirm PIN',
      };

  String? get _subtitle => switch (_step) {
        _Step.enterHidden   => 'This PIN reveals your visible content',
        _Step.confirmHidden => 'This PIN reveals your visible content',
        _Step.enterPrivate  => null,
        _Step.confirmPrivate => null,
      };

  void _onKey(String k) {
    if (_saving) return;
    if (k == 'DEL') {
      if (_pin.isNotEmpty) {
        setState(() { _pin = _pin.substring(0, _pin.length - 1); _error = false; });
      }
      return;
    }
    if (_pin.length >= AppConstants.pinLength) return;
    final next = _pin + k;
    setState(() { _pin = next; _error = false; });
    if (next.length == AppConstants.pinLength) _advance(next);
  }

  void _advance(String pin) {
    switch (_step) {
      case _Step.enterHidden:
        setState(() { _hiddenPin = pin; _pin = ''; _step = _Step.confirmHidden; });

      case _Step.confirmHidden:
        if (pin != _hiddenPin) {
          setState(() {
            _pin = ''; _error = true; _errorMsg = "PINs didn't match";
            _step = _Step.enterHidden; _hiddenPin = '';
          });
          return;
        }
        setState(() { _pin = ''; _step = _Step.enterPrivate; });

      case _Step.enterPrivate:
        if (pin == _hiddenPin) {
          // Identical PINs collapse the dual-vault security model.
          setState(() {
            _pin = ''; _error = true;
            _errorMsg = 'Must differ from your other PIN';
          });
          return;
        }
        setState(() { _privatePin = pin; _pin = ''; _step = _Step.confirmPrivate; });

      case _Step.confirmPrivate:
        if (pin != _privatePin) {
          setState(() {
            _pin = ''; _error = true; _errorMsg = "PINs didn't match";
            _step = _Step.enterPrivate; _privatePin = '';
          });
          return;
        }
        _finishSetup();
    }
  }

  Future<void> _finishSetup() async {
    setState(() => _saving = true);
    try {
      final storage = ref.read(secureStorageProvider);
      final keyService = ref.read(keyServiceProvider);

      // Atomic: write Hidden Vault (decoy) credentials first, then prime.
      // On any failure the try-catch below rolls back what was written.
      await storage.write(AppConstants.pinDecoyKey, _hiddenPin);
      await keyService.getOrCreateVaultKey(AppConstants.vaultKeyDecoy);
      await storage.write(AppConstants.pinRealKey, _privatePin);
      await keyService.getOrCreateVaultKey(AppConstants.vaultKeyReal);

      if (mounted) context.go('/home');
    } catch (_) {
      // Rollback on failure so hasPinsSetupProvider doesn't return partial state.
      try {
        final storage = ref.read(secureStorageProvider);
        await storage.delete(AppConstants.pinDecoyKey);
        await storage.delete(AppConstants.pinRealKey);
      } catch (_) {}
      if (mounted) {
        setState(() {
          _saving = false; _error = true;
          _errorMsg = 'Setup failed — please try again';
          _step = _Step.enterHidden;
          _pin = ''; _hiddenPin = ''; _privatePin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                const Icon(Icons.lock_outline, size: 48, color: Colors.white38),
                const SizedBox(height: 24),
                Text(_label,
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 16)),
                if (_subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(_subtitle!,
                      style: const TextStyle(
                          color: Colors.white24, fontSize: 12)),
                ],
                if (_error) ...[
                  const SizedBox(height: 8),
                  Text(_errorMsg,
                      style: const TextStyle(
                          color: Colors.redAccent, fontSize: 13)),
                ],
                const SizedBox(height: 32),
                _PinDots(filled: _pin.length, error: _error),
                const SizedBox(height: 40),
                if (_saving)
                  const CircularProgressIndicator(color: Colors.white38)
                else
                  _PinPad(onKey: _onKey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinDots extends StatelessWidget {
  final int filled;
  final bool error;
  const _PinDots({required this.filled, this.error = false});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(AppConstants.pinLength,
            (i) => Container(
              margin: const EdgeInsets.all(8),
              width: 12, height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: error
                    ? Colors.redAccent
                    : (i < filled ? Colors.white : Colors.white24),
              ),
            )),
      );
}

class _PinPad extends StatelessWidget {
  final void Function(String) onKey;
  const _PinPad({required this.onKey});

  static const _keys = ['1','2','3','4','5','6','7','8','9','','0','DEL'];

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.2,
        children: _keys.map((k) => k.isEmpty
            ? const SizedBox()
            : TextButton(
                onPressed: () => onKey(k),
                child: Text(k == 'DEL' ? '⌫' : k,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 22)),
              )).toList(),
      );
}
