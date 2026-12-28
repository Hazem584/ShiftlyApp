import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/slide_action_chevrons_state.dart';

class SlideActionChevrons extends StatefulWidget {
  const SlideActionChevrons({
    super.key,
    required this.accent,
    required this.rtl,
    required this.idle,
  });

  final Color accent;
  final bool rtl;
  final bool idle;

  @override
  State<SlideActionChevrons> createState() => SlideActionChevronsState();
}
