class CreateHolidayResult {
  const CreateHolidayResult({
    required this.name,
    required this.date,
    required this.isPaid,
    required this.workPayMultiplier,
  });

  final String name;
  final String date;
  final bool isPaid;
  final double workPayMultiplier;
}
