enum EmployeeAttendanceFilter { onShift, present, late, absent }

String employeeAttendanceFilterValue(EmployeeAttendanceFilter filter) =>
    switch (filter) {
      EmployeeAttendanceFilter.onShift => 'ON_SHIFT',
      EmployeeAttendanceFilter.present => 'PRESENT',
      EmployeeAttendanceFilter.late => 'LATE',
      EmployeeAttendanceFilter.absent => 'ABSENT',
    };
