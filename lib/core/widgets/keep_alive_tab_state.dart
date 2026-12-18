import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/keep_alive_tab.dart';

class KeepAliveTabState extends State<KeepAliveTab>
    with AutomaticKeepAliveClientMixin<KeepAliveTab> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
