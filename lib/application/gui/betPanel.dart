import 'package:flutter/material.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/logic/cardType.dart';
import 'package:wizard/logic/wizard.dart';

/*
Lets the user put the bet with - and + buttons. Only the allowed bets can be
chosen: 0 up to the number of cards, and if the user bids last not the number
that would make the sum of all bets equal the number of cards.
 */
class BetPanel extends StatelessWidget {
  const BetPanel(this.wizard,
      {required this.bet, required this.onChanged, required this.onConfirm});

  final Wizard wizard;
  final int bet;
  final ValueChanged<int> onChanged;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    List<int> allowed = wizard.usersAllowedBets;
    int index = allowed.indexOf(bet);
    int forbidden = wizard.roundNumber - wizard.betsNumber;
    bool lastBidder = wizard.dealer == human &&
        forbidden >= 0 &&
        forbidden <= wizard.roundNumber;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              icon: const Icon(Icons.remove),
              onPressed: index > 0 ? () => onChanged(allowed[index - 1]) : null,
            ),
            SizedBox(
              width: 64,
              child: Text('$bet',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            IconButton.filledTonal(
              icon: const Icon(Icons.add),
              onPressed: index < allowed.length - 1
                  ? () => onChanged(allowed[index + 1])
                  : null,
            ),
            const SizedBox(width: 16),
            FilledButton(onPressed: onConfirm, child: Text('Bet $bet')),
          ],
        ),
        if (lastBidder)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'You bid last: $forbidden is not allowed '
              '(all bets would add up to ${wizard.roundNumber})',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

/*
Shown when a wizard was turned up and the user is the dealer.
 */
class TrumpPicker extends StatelessWidget {
  const TrumpPicker(this.wizard);

  final Wizard wizard;

  static const List<CardType> suits = [
    CardType.CLUB,
    CardType.DIAMOND,
    CardType.HEART,
    CardType.SPADE
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      children: [
        for (CardType suit in suits)
          FilledButton.tonal(
            onPressed: () => wizard.chooseTrump(suit),
            child: Text(suitName(suit),
                style: TextStyle(fontSize: 16, color: suitColor(suit))),
          ),
      ],
    );
  }
}
