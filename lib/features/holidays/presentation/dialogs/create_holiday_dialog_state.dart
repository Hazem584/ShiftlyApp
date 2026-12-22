import 'package:flutter/material.dart';
import 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_dialog.dart';
import 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_dialog_view.dart';

class CreateHolidayDialogState extends State<CreateHolidayDialog> {
  final _nameCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  late bool _isPaid = widget.defaultPaid;
  late double _multiplier =
      const [1.0, 1.5, 2.0, 3.0].contains(widget.defaultMultiplier)
      ? widget.defaultMultiplier
      : 2.0;
  String? _nameError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _selectedDate = picked);
  }

  void _save(String dateStr) {
    final name = _nameCtrl.text.trim();
    if (name.length < 2) {
      setState(() => _nameError = 'Enter at least 2 characters.');
      return;
    }
    Navigator.of(context).pop(
      CreateHolidayResult(
        name: name,
        date: dateStr,
        isPaid: _isPaid,
        workPayMultiplier: _multiplier,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = _selectedDate.month.toString().padLeft(2, '0');
    final d = _selectedDate.day.toString().padLeft(2, '0');
    final dateStr = '${_selectedDate.year}-$m-$d';
    return buildCreateHolidayDialogView(
      context: context,
      nameCtrl: _nameCtrl,
      nameError: _nameError,
      dateStr: dateStr,
      isPaid: _isPaid,
      multiplier: _multiplier,
      onNameChanged: () {
        if (_nameError != null) setState(() => _nameError = null);
      },
      onPickDate: _pickDate,
      onPaidChanged: (v) => setState(() => _isPaid = v),
      onMultiplierChanged: (v) => setState(() => _multiplier = v),
      onSave: () => _save(dateStr),
    );
  }
}
