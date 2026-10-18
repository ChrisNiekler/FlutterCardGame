import 'package:flutter/material.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/logic/gamecard.dart';

// width / height of the card images
const double cardAspect = 691 / 1056;

/*
Shows the front of a card. With highlight the card gets a golden frame,
e.g. for the card that won the trick.
 */
class CardImage extends StatelessWidget {
  const CardImage(this.card, {required this.height, this.highlight = false});

  final GameCard card;
  final double height;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      height: height,
      highlight: highlight,
      child: Image.asset('images/cards/$card.png', fit: BoxFit.cover),
    );
  }
}

/*
Shows the back of a card in one of the colors red, green, blue, purple, gray
or yellow.
 */
class CardBack extends StatelessWidget {
  const CardBack(this.color, {required this.height});

  final String color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      height: height,
      child: Image.asset('images/cards/${color}_back.png', fit: BoxFit.cover),
    );
  }
}

class _CardFrame extends StatelessWidget {
  const _CardFrame(
      {required this.height, required this.child, this.highlight = false});

  final double height;
  final Widget child;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    double radius = height * 0.06;
    return Container(
      height: height,
      width: height * cardAspect,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: highlight ? Border.all(color: gold, width: 3) : null,
        boxShadow: [
          BoxShadow(
            color: highlight ? gold.withValues(alpha: 0.6) : Colors.black45,
            blurRadius: highlight ? 12 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}
