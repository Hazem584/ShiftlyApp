import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_two_factor_service.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';

import 'two_factor_auth_tile.dart';
import 'two_factor_disable_dialog.dart';
import 'two_factor_setup_dialog.dart';
import 'two_factor_switch.dart';

class TwoFactorAuthTileState extends State<TwoFactorAuthTile> {
  List<TotpFactorInfo> _factors = const [];
  bool _busy = false;
  TotpTwoFactorService? get _service =>
      getIt.isRegistered<TotpTwoFactorService>()
      ? getIt<TotpTwoFactorService>()
      : null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = _service;
    if (s == null) return;
    try {
      final list = await s.listVerifiedFactors();
      if (mounted) setState(() => _factors = list);
    } catch (error) {
      if (mounted) {
        ToastService.error(
          context,
          message: ApiErrorParser.parse(error).message,
        );
      }
    }
  }

  Future<void> _toggle(bool enable) async {
    final s = _service;
    if (s == null || _busy) return;
    setState(() => _busy = true);
    try {
      if (enable) {
        final coordinator = context.read<SessionCoordinator?>();
        final enrolled = await s.enrollTotp(
          accountLabel: coordinator?.state.currentUser?.email,
        );
        if (!mounted) return;
        final ok = await showTwoFactorSetupDialog(
          context,
          service: s,
          factorId: enrolled.factorId,
          secret: enrolled.secret,
          uri: enrolled.uri,
        );
        if (ok && mounted) {
          ToastService.success(
            context,
            message: context.tr('Two-factor authentication enabled'),
          );
        }
      } else if (_factors.isNotEmpty) {
        final ok = await showTwoFactorDisableDialog(
          context,
          service: s,
          factorId: _factors.first.id,
        );
        if (ok && mounted) {
          ToastService.success(
            context,
            message: context.tr('Two-factor authentication disabled'),
          );
        }
      }
      await _load();
    } catch (e) {
      if (mounted)
        ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_service == null) return const SizedBox.shrink();
    return buildTwoFactorSwitch(
      context,
      _factors.isNotEmpty,
      _busy ? null : _toggle,
    );
  }
}
