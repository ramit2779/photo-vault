import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/app_providers.dart';

enum _DecoyStep { enter, confirm }

class DecoyPinScreen extends ConsumerStatefulWidget {
  const DecoyPinScreen({super.key});

  @override
  ConsumerState<DecoyPinScreen> createState() => _DecoyPinScreenState();
}

class _DecoyPinScreenState extends ConsumerState<DecoyPinScreen> {
  _DecoyStep _step = _DecoyStep.enter;
  String _pin = '';
  String _firstPin = '';
  bool _error = false;
  bool _saving = false;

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
    if (_step == _DecoyStep.enter) {
      setState(() { _firstPin = pin; _pin = ''; _step = _DecoyStep.confirm; });
    } else {
      _confirm(pin);
    }
  }

  Future<void> _confirm(String pin) async {
    if (pin != _firstPin) {
      setState(() { _pin = ''; _error = true; _step = _DecoyStep.enter; _firstPin = ''; });
      return;
    }
    setState(() => _saving = true);
    await ref.read(secureStorageProvider).write(AppConstants.pinDecoyKey, pin);
    await ref.read(keyServiceProvider).getOrCreateVaultKey(AppConstants.vaultKeyDecoy);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final label = _step == _DecoyStep.enter
        ? 'Set Hidden Vault PIN'
        : 'Confirm Hidden Vault PIN';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Hidden Vault PIN'),
      ),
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
                const Icon(Icons.shield_outlined, size: 48, color: Colors.white38),
                const SizedBox(height: 24),
                Text(label,
                    style: const TextStyle(color: Colors.white60, fontSize: 16)),
                if (_error) ...[
                  const SizedBox(height: 8),
                  const Text("PINs didn't match",
                      style: TextStyle(color: Colors.redAccent, fontSize: 13)),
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
