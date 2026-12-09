import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';

Widget buildPublicHolidayCard(
  BuildContext context,
  PublicHolidayModel holiday, {
  required bool isManager,
  VoidCallback? onDelete,
}) {
  final localizations = MaterialLocalizations.of(context);
  final date = DateTime.tryParse(holiday.date);
  return SurfaceCard(
    key: ValueKey('public-holiday-${holiday.id}'),
    padding: EdgeInsets.zero,
    child: ListTile(
      leading: Icon(
        Icons.celebration_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(holiday.name),
      subtitle: Text(
        [
          date == null ? holiday.date : localizations.formatMediumDate(date),
          context.tr(holiday.isPaid ? 'Paid holiday' : 'Unpaid holiday'),
          '${holiday.workPayMultiplier}x',
        ].join(' · '),
      ),
      trailing: isManager
          ? IconButton(
              tooltip: localizations.deleteButtonTooltip,
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            )
          : null,
    ),
  );
}
