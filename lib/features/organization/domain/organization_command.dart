sealed class OrganizationCommand {
  const OrganizationCommand();
}

final class OrganizationEmployeeChange extends OrganizationCommand {
  const OrganizationEmployeeChange({
    required this.jobTitle,
    required this.status,
  });
  final String jobTitle, status;
}

final class OrganizationPayrollAdjustment extends OrganizationCommand {
  const OrganizationPayrollAdjustment({
    required this.kind,
    required this.amount,
    required this.effectiveDate,
    required this.reason,
  });
  final String kind, effectiveDate, reason;
  final double amount;
}

final class OrganizationScheduleAssignment extends OrganizationCommand {
  const OrganizationScheduleAssignment({
    required this.templateId,
    required this.weekdays,
    required this.effectiveDate,
  });
  final String templateId, effectiveDate;
  final List<int> weekdays;
}

typedef OrganizationTemplate = ({String id, String name});
