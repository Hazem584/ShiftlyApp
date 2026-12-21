import 'package:flutter/material.dart';

export 'app_radii.dart';
export 'app_spacing.dart';

abstract final class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x07133B28), blurRadius: 20, offset: Offset(0, 6)),
  ];
}
