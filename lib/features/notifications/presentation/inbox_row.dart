import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/notification_record.dart';
import 'cubit/notifications_cubit.dart';
import 'utils/notification_destination.dart';

class InboxRow extends StatelessWidget {
  const InboxRow(this.item, {super.key});
  final NotificationRecord item;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsCubit>();
    final scope = cubit.scope;
    final linked =
        scope != null && resolveNotificationDestination(scope, item) != null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        item.isUnread
            ? Icons.mark_email_unread_outlined
            : Icons.drafts_outlined,
        color: item.isUnread ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(
        item.title,
        style: TextStyle(
          fontWeight: item.isUnread ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(item.message),
      trailing: linked ? const Icon(Icons.chevron_right) : null,
      onTap:
          cubit.state.markingIds.contains(item.id) ||
              cubit.state.refreshing ||
              (!linked && !item.isUnread)
          ? null
          : () async {
              if (item.isUnread) await cubit.markRead(item.id);
              if (context.mounted && linked && scope == cubit.scope) {
                Navigator.pop(context, item);
              }
            },
    );
  }
}
