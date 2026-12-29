import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_search_bar.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_status_filter_chips.dart';

class EmployeeSearchBarState extends State<EmployeeSearchBar> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );

  Timer? _debounce;

  @override
  void didUpdateWidget(covariant EmployeeSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery &&
        widget.initialQuery != _controller.text) {
      _controller.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();

    _controller.dispose();
    super.dispose();
  }

  void _schedule(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) widget.onChanged(value);
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() {});
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
    child: Column(
      children: [
        TextField(
          focusNode: widget.focus,
          key: const Key('employee-search'),
          controller: _controller,
          onSubmitted: (v) {
            _debounce?.cancel();
            widget.onChanged(v);
          },
          onChanged: _schedule,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            hintText: context.tr('Name, phone, email or job'),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: context.tr('Clear'),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: _clear,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: EmployeeStatusFilterChips(
            attendanceFilter: widget.attendanceFilter,
            status: widget.status,
            onAttendanceChanged: widget.onAttendanceChanged,
            onStatusChanged: widget.onStatusChanged,
          ),
        ),
      ],
    ),
  );
}
