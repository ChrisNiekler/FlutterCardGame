import 'package:flutter/material.dart';
import 'package:wizard/application/gui/scoreboard.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/logic/wizard.dart';

/*
A panel in the middle of the table, used for the round summary and the end
of the game.
 */
class _TablePanel extends StatelessWidget {
  const _TablePanel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Card(
          margin: const EdgeInsets.all(16),
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
Shown after every round except the last one: how every player did in this
round, and a button to start the next round.
 */
class RoundSummary extends StatelessWidget {
  const RoundSummary(this.wizard);

  final Wizard wizard;

  @override
  Widget build(BuildContext context) {
    TextTheme text = Theme.of(context).textTheme;
    int round = wizard.roundNumber;

    return _TablePanel(
      title: 'Round $round of ${wizard.lastRound}',
      children: [
        gridRow(const SizedBox(), firstFlex: 2, cells: [
          for (String title in ['bet', 'won', 'points', 'total'])
            _cell(Text(title, style: text.labelSmall)),
        ]),
        for (int seat = 0; seat < wizard.playerAmount; seat++)
          _row(context, seat, round),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: wizard.nextRound,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Next round'),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, int seat, int round) {
    var player = wizard.players[seat];
    int bet = player.betsList[round - 1];
    int tricks = player.tricksList[round - 1];
    int total = player.pointsList[round - 1];
    int points = round > 1 ? total - player.pointsList[round - 2] : total;
    TextTheme text = Theme.of(context).textTheme;
    TextStyle? style = text.bodyMedium;
    return gridRow(
        _cell(
            Text(player.name,
                style: style?.copyWith(fontWeight: FontWeight.bold)),
            left: true),
        firstFlex: 2,
        cells: [
          _cell(Text('$bet', style: style)),
          _cell(Text('$tricks', style: style)),
          _cell(Text(points > 0 ? '+$points' : '$points',
              style: style?.copyWith(
                  color: bet == tricks ? madeBet : missedBet,
                  fontWeight: FontWeight.bold))),
          _cell(Text('$total', style: style)),
        ]);
  }

  Widget _cell(Widget child, {bool left = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Align(
            alignment: left ? Alignment.centerLeft : Alignment.center,
            child: child),
      );
}

/*
Shown after the last round: who has won, the whole scoreboard, and buttons
to play again or to go back to the menu.
 */
class GameOverPanel extends StatelessWidget {
  const GameOverPanel(this.wizard,
      {required this.onPlayAgain, required this.onMenu});

  final Wizard wizard;
  final VoidCallback onPlayAgain;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    List<int> leaders = wizard.leaders;
    String title;
    if (leaders.length > 1) {
      title = leaders.contains(human)
          ? 'A tie – you share the win!'
          : 'A tie between ${_names(leaders)}';
    } else {
      title = leaders.first == human
          ? 'You win! 🎉'
          : '${wizard.players[leaders.first].name} wins';
    }

    return _TablePanel(
      title: title,
      children: [
        Flexible(child: SingleChildScrollView(child: ScoreTable(wizard))),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: onMenu,
              icon: const Icon(Icons.home),
              label: const Text('Back to menu'),
            ),
            FilledButton.icon(
              onPressed: onPlayAgain,
              icon: const Icon(Icons.replay),
              label: const Text('Play again'),
            ),
          ],
        ),
      ],
    );
  }

  String _names(List<int> seats) =>
      seats.map((seat) => wizard.players[seat].name).join(' and ');
}
