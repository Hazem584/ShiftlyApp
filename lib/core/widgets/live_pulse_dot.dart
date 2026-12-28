import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/live_pulse_dot_state.dart';

class LivePulseDot extends StatefulWidget {
  const LivePulseDot({
    super.key,
    required this.color,
    this.size = 8,
    this.active = true,
  });

  final Color color;
  final double size;
  final bool active;

  @override
  State<LivePulseDot> createState() => LivePulseDotState();
}
