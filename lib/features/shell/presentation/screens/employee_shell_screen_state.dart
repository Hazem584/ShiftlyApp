import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/tab_entrance.dart';
import 'package:shiftly/core/widgets/workspace_content_frame.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_bottom_navigation.dart';
import 'package:shiftly/features/shell/presentation/screens/employee_shell_screen.dart';
import 'package:shiftly/features/shell/presentation/screens/employee_shell_tabs.dart';
import 'package:shiftly/features/shell/presentation/widgets/workspace_navigation_rail.dart';

class EmployeeShellScreenState extends State<EmployeeShellScreen> {
  late int _selectedIndex = widget.initialTab;
  late final Set<int> _mountedTabs = {widget.initialTab};

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
      _mountedTabs.add(index);
    });
  }

  @override
  void didUpdateWidget(covariant EmployeeShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedIndex = widget.initialTab;
      _mountedTabs.add(widget.initialTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 840 && size.height >= 600;
    return PopScope<Object?>(
      canPop: _selectedIndex == 0 || Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectTab(0);
      },
      child: Scaffold(
        body: Row(
          children: [
            if (wide) ...[
              WorkspaceNavigationRail(
                extended: size.width >= 1200,
                employee: true,
                selectedIndex: _selectedIndex,
                onSelected: _selectTab,
              ),
              const VerticalDivider(width: 1),
            ],
            Expanded(
              child: WorkspaceContentFrame(
                framed: wide,
                child: SafeArea(
                  child: TabEntrance(
                    index: _selectedIndex,
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: buildEmployeeShellTabs(
                        context,
                        selectedIndex: _selectedIndex,
                        initialAttendanceTab: widget.initialAttendanceTab,
                        mountedTabs: _mountedTabs,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : EmployeeBottomNavigation(
                selectedIndex: _selectedIndex,
                onSelected: _selectTab,
              ),
      ),
    );
  }
}
