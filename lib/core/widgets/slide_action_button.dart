import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/slide_action_button_state.dart';

/// Swipe-to-confirm action pill (supports RTL drag, haptics, and tap fallback).
class SlideActionButton extends StatefulWidget {
  const SlideActionButton({
    super.key,
    required this.label,
    required this.icon,
    this.onConfirmed,
    this.busy = false,
    this.accentColor,
    this.allowTap = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onConfirmed;
  final bool busy;
  final Color? accentColor;
  final bool allowTap;

  @override
  State<SlideActionButton> createState() => SlideActionButtonState();
}
