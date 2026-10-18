import 'dart:math';

import 'package:flutter/material.dart';
import 'package:wizard/application/gui/betPanel.dart';
import 'package:wizard/application/gui/cards.dart';
import 'package:wizard/application/gui/roundSummary.dart';
import 'package:wizard/application/gui/scoreboard.dart';
import 'package:wizard/application/gui/seat.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/logic/cardType.dart';
import 'package:wizard/logic/gamecard.dart';
import 'package:wizard/logic/wizard.dart';

/*
  This is the GamePage, the screen where the game will take place.
  The game itself runs in the Wizard class, this page only shows its state
  and passes the user's choices on to it.
 */
class GamePage extends StatefulWidget {
  GamePage({required this.amountPlayers, this.difficulty = 0});

  final int amountPlayers;
  final int difficulty;

  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final Wizard wizard;

  // the bet that is selected in the bet panel
  int _bet = 0;
  int _betRound = 0;

  @override
  void initState() {
    super.initState();
    wizard = Wizard(
        playerAmount: widget.amountPlayers, difficulty: widget.difficulty);
    wizard.start();
  }

  @override
  void dispose() {
    wizard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        body: Container(
          decoration: feltBackground,
          child: SafeArea(
            child: ListenableBuilder(
              listenable: wizard,
              builder: (context, _) {
                _updateBet();
                return Column(
                  children: [
                    _topBar(context),
                    Expanded(
                      child: LayoutBuilder(
                          builder: (context, constraints) =>
                              _table(constraints)),
                    ),
                    _userArea(context),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // TOP BAR -----------------------------------------------------------------

  Widget _topBar(BuildContext context) {
    TextTheme text = Theme.of(context).textTheme;
    GameCard? trumpCard = wizard.trumpCard;
    CardType? trump = wizard.trumpType;
    String trumpText;
    if (wizard.phase == GamePhase.choosingTrump) {
      trumpText = 'choosing…';
    } else if (trump == null) {
      trumpText = 'none';
    } else {
      trumpText = suitName(trump);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          Text('Round ${wizard.roundNumber} / ${wizard.lastRound}',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          if (trumpCard != null) ...[
            CardImage(trumpCard, height: 40),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trump', style: text.labelSmall),
                Text(trumpText,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: trump != null ? suitColor(trump) : null)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: () => showScoreboard(context, wizard),
            icon: const Icon(Icons.leaderboard),
            label: const Text('Scoreboard'),
          ),
        ],
      ),
    );
  }

  // TABLE -------------------------------------------------------------------

  /*
  The computer players sit on a half circle around the table, in the order in
  which they play (clockwise, starting left of the user). The card a player
  has played lies between the player and the middle of the table.
   */
  Widget _table(BoxConstraints constraints) {
    double w = constraints.maxWidth;
    double h = constraints.maxHeight;
    int n = wizard.playerAmount;
    int opponents = n - 1;
    double cx = w / 2;
    double cy = h * 0.48;
    double backHeight = min(h * 0.11, 64);
    double playedHeight = min(h * (n >= 5 ? 0.2 : 0.24),
        w * (n >= 5 ? 0.17 : 0.2) / cardAspect);
    double playedWidth = playedHeight * cardAspect;
    const double seatWidth = 130;

    double angle(int seat) => pi - (seat - 0.5) * pi / opponents;

    List<Widget> children = [];
    for (int seat = 1; seat < n; seat++) {
      double a = angle(seat);
      double x = cx + w * 0.36 * cos(a);
      double y = cy - h * 0.36 * sin(a);
      children.add(Positioned(
        left: (x - seatWidth / 2).clamp(0, w - seatWidth),
        top: max(0, y - (backHeight + 44) / 2),
        width: seatWidth,
        child: Center(
            child: OpponentSeat(wizard, seat, cardHeight: backHeight)),
      ));
    }

    // the played cards, the last played card on top
    double trickY = h * 0.58;
    for (int seat in wizard.trickSeats) {
      GameCard card = wizard.tableCards[seat]!;
      double x, y;
      if (seat == human) {
        x = cx;
        y = trickY + h * 0.17;
      } else {
        double a = angle(seat);
        x = cx + w * 0.13 * cos(a);
        y = trickY - h * 0.13 * sin(a);
      }
      children.add(Positioned(
        left: x - playedWidth / 2,
        top: y - playedHeight / 2,
        child: CardImage(card,
            height: playedHeight,
            highlight: wizard.phase == GamePhase.trickDone &&
                wizard.trickWinner == seat),
      ));
    }

    if (wizard.phase == GamePhase.roundDone) {
      children.add(Positioned.fill(child: RoundSummary(wizard)));
    } else if (wizard.phase == GamePhase.gameOver) {
      children.add(Positioned.fill(
        child: GameOverPanel(
          wizard,
          onPlayAgain: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => GamePage(
                    amountPlayers: widget.amountPlayers,
                    difficulty: widget.difficulty)),
          ),
          onMenu: () => Navigator.pop(context),
        ),
      ));
    }

    return Stack(clipBehavior: Clip.none, children: children);
  }

  // USER AREA ---------------------------------------------------------------

  Widget _userArea(BuildContext context) {
    bool usersTurn = wizard.isUsersTurn;
    double cardHeight = min(MediaQuery.of(context).size.height * 0.16, 140);

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
      decoration: const BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              PlayerLabel(wizard, human),
              const SizedBox(width: 12),
              Expanded(
                child: Text(_status(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
            ],
          ),
          if (usersTurn && wizard.phase == GamePhase.bidding)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: BetPanel(
                wizard,
                bet: _bet,
                onChanged: (bet) => setState(() => _bet = bet),
                onConfirm: () => wizard.placeBet(_bet),
              ),
            ),
          if (wizard.phase == GamePhase.choosingTrump &&
              wizard.dealer == human)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TrumpPicker(wizard),
            ),
          const SizedBox(height: 8),
          _hand(cardHeight),
        ],
      ),
    );
  }

  String _status() {
    String name(int seat) => wizard.players[seat].name;
    int seat = wizard.currentPlayer;
    switch (wizard.phase) {
      case GamePhase.choosingTrump:
        return wizard.dealer == human
            ? 'A wizard was turned up – choose the trump'
            : '${name(wizard.dealer)} turned up a wizard and chooses the trump…';
      case GamePhase.bidding:
        return seat == human
            ? 'How many tricks will you win?'
            : '${name(seat)} is bidding…';
      case GamePhase.playing:
        if (seat != human) return '${name(seat)} is playing…';
        CardType? suit = wizard.usersSuitToFollow;
        if (suit == null) return 'Your turn – play any card';
        String symbol = suitName(suit);
        bool hasSuit = wizard.user.handCards.any((c) => c.cardType == suit);
        return hasSuit
            ? 'Your turn – follow $symbol (or play a wizard or jester)'
            : 'Your turn – you have no $symbol, play any card';
      case GamePhase.trickDone:
        int winner = wizard.trickWinner!;
        return winner == human
            ? 'You win the trick'
            : '${name(winner)} wins the trick';
      case GamePhase.roundDone:
        return 'Round over';
      case GamePhase.gameOver:
        return 'Game over';
    }
  }

  /*
  The hand of the user, sorted by suit. While it is the user's turn the cards
  that may be played are lifted and the others are dimmed.
  More than 10 cards are shown in two rows.
   */
  Widget _hand(double cardHeight) {
    List<GameCard> hand = _sortedHand();
    List<GameCard> playable = wizard.usersPlayableCards;
    bool choosing = playable.isNotEmpty;
    int rows = hand.length > 10 ? 2 : 1;
    double height = rows == 2 ? cardHeight * 0.8 : cardHeight;
    const double lift = 12;

    if (hand.isEmpty) return SizedBox(height: cardHeight + lift);

    int perRow = (hand.length / rows).ceil();
    return LayoutBuilder(builder: (context, constraints) {
      double w = constraints.maxWidth;
      double cardWidth = height * cardAspect;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int r = 0; r < rows; r++)
            Builder(builder: (context) {
              List<GameCard> cards =
                  hand.skip(r * perRow).take(perRow).toList();
              double step = cards.length > 1
                  ? min(cardWidth + 4, (w - cardWidth) / (cards.length - 1))
                  : 0;
              double left = (w - cardWidth - step * (cards.length - 1)) / 2;
              return SizedBox(
                height: height + lift,
                child: Stack(
                  children: [
                    for (int i = 0; i < cards.length; i++)
                      AnimatedPositioned(
                        key: ObjectKey(cards[i]),
                        duration: const Duration(milliseconds: 150),
                        left: left + i * step,
                        top: choosing && playable.contains(cards[i])
                            ? 0
                            : lift,
                        child: Semantics(
                          label: cardName(cards[i]),
                          button: true,
                          enabled: !choosing || playable.contains(cards[i]),
                          child: GestureDetector(
                            onTap: () => wizard.playCard(cards[i]),
                            // darkened instead of transparent, so the
                            // overlapping cards don't shine through
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                  choosing && !playable.contains(cards[i])
                                      ? Colors.black.withValues(alpha: 0.55)
                                      : Colors.transparent,
                                  BlendMode.srcATop),
                              child: CardImage(cards[i], height: height),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
        ],
      );
    });
  }

  static const List<CardType> _suitOrder = [
    CardType.WIZARD,
    CardType.CLUB,
    CardType.DIAMOND,
    CardType.SPADE,
    CardType.HEART,
    CardType.JESTER,
  ];

  List<GameCard> _sortedHand() {
    List<GameCard> hand = List.of(wizard.user.handCards);
    hand.sort((a, b) {
      int bySuit = _suitOrder
          .indexOf(a.cardType)
          .compareTo(_suitOrder.indexOf(b.cardType));
      return bySuit != 0 ? bySuit : b.value.compareTo(a.value);
    });
    return hand;
  }

  // HELPERS -----------------------------------------------------------------

  // keeps the selected bet valid; starts every round at the lowest bet
  void _updateBet() {
    if (wizard.phase != GamePhase.bidding || !wizard.isUsersTurn) return;
    List<int> allowed = wizard.usersAllowedBets;
    if (_betRound != wizard.roundNumber) {
      _betRound = wizard.roundNumber;
      _bet = allowed.first;
    }
    if (!allowed.contains(_bet)) {
      _bet = allowed.reduce(
          (a, b) => (a - _bet).abs() <= (b - _bet).abs() ? a : b);
    }
  }

  Future<void> _confirmLeave() async {
    if (wizard.phase == GamePhase.gameOver) {
      Navigator.pop(context);
      return;
    }
    bool? leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the game?'),
        content: const Text('The current game will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }
}
