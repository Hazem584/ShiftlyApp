import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/biometric_lock_service.dart';
import 'package:shiftly/core/services/toast_service.dart';

class BiometricLockTile extends StatefulWidget {
  const BiometricLockTile({super.key});

  @override
  State<BiometricLockTile> createState() => _BiometricLockTileState();
}

class _BiometricLockTileState extends State<BiometricLockTile> {
  bool _supported = false;
  bool _enabled = false;
  bool _loaded = false;

  BiometricLockService? get _service =>
      getIt.isRegistered<BiometricLockService>()
          ? getIt<BiometricLockService>()
          : null;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final service = _service;
    if (service == null) return;
    final supported = await service.isSupported();
    if (!mounted) return;
    setState(() {
      _supported = supported;
      _enabled = service.isEnabled();
      _loaded = true;
    });
  }

  Future<void> _toggle(bool next) async {
    final service = _service;
    if (service == null) return;
    final res = await service.authenticateWithResult(
      context.tr('Confirm biometric lock change'),
    );
    if (!res.ok || !mounted) {
      if (mounted) {
        ToastService.info(
          context,
          message: context.tr(res.errorKey ?? 'Biometric verification cancelled'),
        );
      }
      return;
    }
    await service.setEnabled(next);
    if (mounted) setState(() => _enabled = next);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || !_supported) return const SizedBox.shrink();
    return Column(
      children: [
        const SizedBox(height: 14),
        Card(
          child: SwitchListTile(
            key: const Key('biometric-lock-switch'),
            secondary: const Icon(Icons.fingerprint_rounded),
            title: Text(context.tr('Biometric app lock')),
            subtitle: Text(
              context.tr('Require fingerprint or face unlock when opening'),
            ),
            value: _enabled,
            onChanged: _toggle,
          ),
        ),
      ],
    );
  }
}
