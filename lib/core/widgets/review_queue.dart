import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/review_queue_state.dart';

/// Cards have stable keys so a decision animates only the affected row.
class ReviewQueue extends StatefulWidget {
  const ReviewQueue({super.key, required this.cards});

  final List<Widget> cards;

  @override
  State<ReviewQueue> createState() => ReviewQueueState();
}
