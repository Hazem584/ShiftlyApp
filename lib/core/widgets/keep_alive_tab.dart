import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/keep_alive_tab_state.dart';

class KeepAliveTab extends StatefulWidget {
  const KeepAliveTab({required this.child, super.key});

  final Widget child;

  @override
  State<KeepAliveTab> createState() => KeepAliveTabState();
}
