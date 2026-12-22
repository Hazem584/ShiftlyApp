import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:uuid/uuid.dart';

import '../domain/support_models.dart';
import 'support_detail_actions.dart';
import 'support_detail_body.dart';
import 'support_detail_scaffold.dart';
import 'support_detail_screen.dart';

class SupportDetailScreenState extends State<SupportDetailScreen> {
  final _reply = TextEditingController();
  SupportTicket? _ticket;
  String? _error;
  bool _loading = false, _sending = false, _refreshRequested = false;
  late final Timer _timer;
  String _replyId = const Uuid().v4();
  @override
  void initState() {
    super.initState();
    _load();
    _timer = pollVisibleSupportTicket(context, () {
      if (_loading || _sending || _ticket?.canReply == false) return;
      unawaited(_load());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _reply.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) {
      _refreshRequested = true;
      return;
    }
    _loading = true;
    try {
      final t = await widget.repository.get(widget.id);
      if (mounted) setState(() => (_ticket = t, _error = null));
    } catch (e) {
      if (mounted) setState(() => _error = supportLoadError(e));
    } finally {
      _loading = false;
      if (_refreshRequested && mounted) {
        _refreshRequested = false;
        unawaited(_load());
      }
    }
  }

  Future<void> _send() async {
    if (_sending || _ticket?.canReply != true || _reply.text.trim().isEmpty) {
      return;
    }
    setState(() => (_sending = true, _error = null));
    try {
      await widget.repository.reply(
        id: widget.id,
        clientId: _replyId,
        body: _reply.text.trim(),
      );
      if (!mounted) return;
      _reply.clear();
      _replyId = const Uuid().v4();
      await _load();
    } catch (e) {
      if (mounted) setState(() => _error = supportReplyError(e));
      if (mounted && e is ApiException && e.statusCode == 409) {
        await _load();
        if (mounted && _ticket?.canReply == true) {
          setState(() => _error = e.message);
        }
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => supportDetailScaffold(
    _load,
    (c) => _ticket == null
        ? buildSupportDetailPlaceholder(c, error: _error, onRetry: _load)
        : SupportDetailBody(
            ticket: _ticket!,
            repository: widget.repository,
            replyController: _reply,
            sending: _sending,
            error: _error,
            onReplyChanged: (_) => _replyId = const Uuid().v4(),
            onSend: _send,
          ),
  );
}
