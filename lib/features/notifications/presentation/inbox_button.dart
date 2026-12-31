import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../domain/entities/notification_record.dart';
import 'cubit/notifications_cubit.dart';
import 'inbox_panel.dart';
import 'utils/notifications_formatters.dart';

class InboxButton extends StatelessWidget {
  const InboxButton(this.unread, {super.key});
  final int unread;
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<NotificationsCubit?>();
    if (cubit == null || cubit.scope == null) return const SizedBox.shrink();
    final count = cubit.state.initialLoading ? unread : cubit.state.unreadCount;
    return IconButton(
      tooltip: context.tr('Notifications'),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
      onPressed: () async {
        final scope = cubit.scope;
        cubit.load(refresh: true);
        final item = await showModalBottomSheet<NotificationRecord>(
          context: context,
          useSafeArea: true,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (_) => FractionallySizedBox(
            heightFactor: .78,
            child: BlocProvider.value(value: cubit, child: const InboxPanel()),
          ),
        );
        if (context.mounted && item != null && cubit.scope == scope) {
          await NotificationsScreenNotificationNavigator.open(
            context,
            scope,
            item,
          );
        }
      },
    );
  }
}
