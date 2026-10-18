import 'dart:math';

import 'package:flutter/material.dart';
import 'package:wizard/application/gui/cards.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/logic/wizard.dart';

// every seat has its own color of card backs
const List<String> seatColors = [
  'red',
  'green',
  'blue',
  'purple',
  'gray',
  'yellow'
];

/*
Name, dealer marker, bet and won tricks of one player.
The label is highlighted when it is the player's turn.
 */
class PlayerLabel extends StatelessWidget {
  const PlayerLabel(this.wizard, this.seat);

  final Wizard wizard;
  final int seat;

  @override
  Widget build(BuildContext context) {
    var player = wizard.players[seat];
    bool active = wizard.currentPlayer == seat &&
        (wizard.phase == GamePhase.bidding ||
            wizard.phase == GamePhase.playing ||
            wizard.phase == GamePhase.choosingTrump);
    bool won =
        wizard.phase == GamePhase.trickDone && wizard.trickWinner == seat;
    String bet = wizard.hasBet(seat) ? '${player.bet}' : '–';
    TextTheme text = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: active ? 0.55 : 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active || won ? gold : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(player.name,
                  style: text.labelLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              if (wizard.dealer == seat) ...[
                const SizedBox(width: 4),
                const DealerChip(),
              ],
            ],
          ),
          Text('bet $bet · won ${player.tricks}', style: text.labelSmall),
        ],
      ),
    );
  }
}

class DealerChip extends StatelessWidget {
  const DealerChip();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Dealer',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: gold,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text('D',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3B2A00))),
      ),
    );
  }
}

/*
A computer player at the table: a small fan of face down cards with the
number of cards in the hand, and the player's label.
 */
class OpponentSeat extends StatelessWidget {
  const OpponentSeat(this.wizard, this.seat, {required this.cardHeight});

  final Wizard wizard;
  final int seat;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    int cards = wizard.players[seat].handCards.length;
    int shown = min(cards, 4);
    double step = cardHeight * cardAspect * 0.28;
    double width = cardHeight * cardAspect + step * max(shown - 1, 0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: cardHeight,
          width: max(width, 1),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int i = 0; i < shown; i++)
                Positioned(
                  left: i * step,
                  child: CardBack(seatColors[seat], height: cardHeight),
                ),
              if (cards > 0)
                Positioned(
                  right: -6,
                  bottom: -6,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: Colors.black87,
                    child: Text('$cards',
                        style: const TextStyle(
                            fontSize: 11, color: Colors.white)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        PlayerLabel(wizard, seat),
      ],
    );
  }
}
