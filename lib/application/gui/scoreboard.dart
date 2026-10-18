import 'package:flutter/material.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/logic/wizard.dart';

/*
This shows the scoreboard with the bets, won tricks and points of every
player for every round of this game.
 */
void showScoreboard(BuildContext context, Wizard wizard) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Scoreboard'),
      contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(child: ScoreTable(wizard)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

/*
A row of equally wide cells after a first column. Used instead of Table,
because the semantics of a Table break when its rows change.
 */
Widget gridRow(Widget first,
    {required List<Widget> cells,
    double? firstWidth,
    int firstFlex = 1,
    Decoration? decoration}) {
  return Container(
    decoration: decoration,
    child: Row(
      children: [
        firstWidth != null
            ? SizedBox(width: firstWidth, child: first)
            : Expanded(flex: firstFlex, child: first),
        for (Widget cell in cells) Expanded(child: cell),
      ],
    ),
  );
}

/*
One row per round, one column per player. Every cell shows the total points
after that round and the bet / won tricks, green if the bet was right.
The header shows the current total, the leading player(s) in gold.
 */
class ScoreTable extends StatelessWidget {
  const ScoreTable(this.wizard);

  final Wizard wizard;

  @override
  Widget build(BuildContext context) {
    TextTheme text = Theme.of(context).textTheme;
    int rounds = wizard.user.pointsList.length; // finished rounds
    List<int> leaders = rounds > 0 ? wizard.leaders : [];

    Widget header = gridRow(
      _cell(Text('Rd', style: text.labelSmall)),
      firstWidth: 28,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white38)),
      ),
      cells: [
        for (int seat = 0; seat < wizard.playerAmount; seat++)
          _cell(Column(
            children: [
              Text(wizard.players[seat].name,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: leaders.contains(seat) ? gold : null)),
              Text('${wizard.totalPoints(seat)}',
                  style: text.titleSmall
                      ?.copyWith(color: leaders.contains(seat) ? gold : null)),
            ],
          )),
      ],
    );

    List<Widget> rows = [
      for (int round = 1; round <= rounds; round++)
        gridRow(_cell(Text('$round', style: text.labelSmall)),
            firstWidth: 28,
            cells: [
              for (int seat = 0; seat < wizard.playerAmount; seat++)
                _scoreCell(context, seat, round),
            ]),
    ];

    // the round that is played right now, only the bets are known
    if (rounds < wizard.roundNumber) {
      rows.add(gridRow(
          _cell(Text('${wizard.roundNumber}', style: text.labelSmall)),
          firstWidth: 28,
          cells: [
            for (int seat = 0; seat < wizard.playerAmount; seat++)
              _cell(Text(
                  wizard.hasBet(seat) ? 'bet ${wizard.players[seat].bet}' : '',
                  style: text.labelSmall?.copyWith(color: Colors.white70))),
          ]));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [header, ...rows],
    );
  }

  Widget _scoreCell(BuildContext context, int seat, int round) {
    var player = wizard.players[seat];
    int bet = player.betsList[round - 1];
    int tricks = player.tricksList[round - 1];
    Color color = bet == tricks ? madeBet : missedBet;
    TextTheme text = Theme.of(context).textTheme;
    return _cell(Column(
      children: [
        Text('${player.pointsList[round - 1]}',
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text('$bet / $tricks', style: text.labelSmall?.copyWith(color: color)),
      ],
    ));
  }

  Widget _cell(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Center(child: child),
      );
}
