import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/core/widgets/review_queue.dart';

class ReviewQueueState extends State<ReviewQueue> {
  final _list = GlobalKey<AnimatedListState>();

  @override
  void didUpdateWidget(ReviewQueue oldWidget) {
    super.didUpdateWidget(oldWidget);
    final duration = motionDuration(context, 240);
    final next = widget.cards.map((card) => card.key).toSet();
    final retained = <Key?>{};
    for (var i = oldWidget.cards.length - 1; i >= 0; i--) {
      final card = oldWidget.cards[i];
      if (next.contains(card.key)) {
        retained.add(card.key);
      } else {
        _list.currentState!.removeItem(
          i,
          (_, animation) => ExcludeSemantics(
            child: IgnorePointer(child: _row(card, animation)),
          ),
          duration: duration,
        );
      }
    }
    for (final (i, card) in widget.cards.indexed) {
      if (!retained.contains(card.key)) {
        _list.currentState!.insertItem(i, duration: duration);
      }
    }
  }

  Widget _row(Widget card, Animation<double> animation) {
    final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return SizeTransition(
      sizeFactor: progress,
      child: FadeTransition(
        opacity: animation,
        child: SlideTransition(
          textDirection: Directionality.of(context),
          position: Tween(
            begin: const Offset(.06, 0),
            end: Offset.zero,
          ).animate(progress),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: card,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedList(
    key: _list,
    shrinkWrap: true,
    primary: false,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    initialItemCount: widget.cards.length,
    itemBuilder: (_, index, animation) => _row(widget.cards[index], animation),
  );
}
