import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/review_queue.dart';

Widget buildFeedCards(List<Widget> cards, {required bool animateReviews}) =>
    animateReviews
    ? ReviewQueue(cards: cards)
    : Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final card in cards)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: card),
        ],
      );
