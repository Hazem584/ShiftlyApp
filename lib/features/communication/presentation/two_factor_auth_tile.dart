import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/communication/presentation/two_factor_setup_dialog.dart';

class TwoFactorAuthTile extends StatefulWidget {
  const TwoFactorAuthTile({super.key});
  @override
  State<TwoFactorAuthTile> createState() => _TwoFactorAuthTileState();
}

class _TwoFactorAuthTileState extends State<TwoFactorAuthTile> {
  List<TotpFactorInfo> _factors = const [];
  bool _busy = false;

  TotpTwoFactorService? get _service =>
      getIt.isRegistered<TotpTwoFactorService>() ? getIt<TotpTwoFactorService>() : null;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = _service;
    if (s == null) return;
    try {
      final list = await s.listVerifiedFactors();
      if (mounted) setState(() => _factors = list);
    } catch (_) {}
  }

  String? _accountLabel() {
    final user = context.read<SessionCoordinator?>()?.state.currentUser;
    if (user == null) return null;
    final name = user.fullName?.trim() ?? '';
    final email = user.email?.trim() ?? '';
    if (name.isNotEmpty && email.isNotEmpty) return '$name ($email)';
    return name.isNotEmpty ? name : (email.isNotEmpty ? email : null);
  }

  Future<void> _toggle(bool enable) async {
    final s = _service;
    if (s == null || _busy) return;
    setState(() => _busy = true);
    try {
      if (enable) {
        final enrolled = await s.enrollTotp(accountLabel: _accountLabel());
        if (!mounted) return;
        final ok = await showTwoFactorSetupDialog(
          context, service: s, factorId: enrolled.factorId, secret: enrolled.secret, uri: enrolled.uri,
        );
        if (ok && mounted) {
          ToastService.success(context, message: context.tr('Two-factor authentication enabled'));
        } else if (!ok) {
          try { await s.disableTotp(enrolled.factorId); } catch (_) {}
        }
      } else if (_factors.isNotEmpty) {
        await s.disableTotp(_factors.first.id);
        if (mounted) ToastService.success(context, message: context.tr('Two-factor authentication disabled'));
      }
      await _load();
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_service == null) return const SizedBox.shrink();
    return Column(
      children: [
        const SizedBox(height: 14),
        Card(
          child: SwitchListTile(
            key: const Key('two-factor-auth-switch'),
            secondary: const Icon(Icons.verified_user_outlined),
            title: Text(context.tr('Two-factor authentication (2FA)')),
            subtitle: Text(context.tr('Protect your account with an authenticator app')),
            value: _factors.isNotEmpty,
            onChanged: _busy ? null : _toggle,
          ),
        ),
      ],
    );
  }
}
