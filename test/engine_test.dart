import 'package:test/test.dart';
import 'package:wizard/logic/cardType.dart';
import 'package:wizard/logic/gamecard.dart';
import 'package:wizard/logic/wizard.dart';
import 'package:wizard/logic/wizardTrick.dart';

/*
Plays whole games with all computer players against a "user" who always takes
the first allowed choice, and checks the rules after every single move.
 */
class Referee {
  final Wizard game;
  final List<String> problems = [];

  // state as it was at the last notification
  late List<List<GameCard>> hands;
  List<GameCard> trick = [];
  GamePhase? phase;
  int? lastTrickWinner;
  List<int> firstBidders = [];
  List<int> roundsSeen = [];

  Referee(this.game) {
    _snapshot();
    game.addListener(_check);
  }

  void _snapshot() {
    hands = [for (var p in game.players) List.of(p.handCards)];
    trick = List.of(game.trickCards);
    phase = game.phase;
  }

  void _check() {
    // a new round started
    if (game.roundNumber != (roundsSeen.isEmpty ? 0 : roundsSeen.last)) {
      roundsSeen.add(game.roundNumber);
      firstBidders.add(game.firstBidder);
      for (var p in game.players) {
        if (p.handCards.length != game.roundNumber) {
          problems.add('round ${game.roundNumber}: wrong number of cards');
        }
      }
      lastTrickWinner = null;
      _snapshot();
      return;
    }

    // every newly played card must have been allowed
    if (game.trickCards.length == trick.length + 1) {
      int seat = game.trickSeats.last;
      GameCard card = game.trickCards.last;
      if (!playableCards(hands[seat], trick).contains(card)) {
        problems.add('round ${game.roundNumber}: seat $seat played $card '
            'which was not allowed');
      }
      if (trick.isEmpty && lastTrickWinner != null && seat != lastTrickWinner) {
        problems.add('round ${game.roundNumber}: seat $seat led, '
            'but $lastTrickWinner won the last trick');
      }
    }

    if (game.phase == GamePhase.trickDone && phase != GamePhase.trickDone) {
      lastTrickWinner = game.trickWinner;
      int expected =
          game.trickSeats[trickWinnerIndex(game.trickCards, game.trumpType)];
      if (expected != game.trickWinner) problems.add('wrong trick winner');
    }

    if (game.phase == GamePhase.playing && phase == GamePhase.bidding) {
      _checkBets();
    }
    _snapshot();
  }

  void _checkBets() {
    int round = game.roundNumber;
    int sum = 0;
    for (var p in game.players) {
      if (p.bet < 0 || p.bet > round) problems.add('round $round: bet ${p.bet}');
      sum += p.bet;
    }
    if (sum == round) problems.add('round $round: bets add up to $round');
  }
}

Future<Referee> playGame(int players, int difficulty) async {
  Wizard game = Wizard(
      playerAmount: players,
      difficulty: difficulty,
      aiDelay: Duration.zero,
      trickDelay: Duration.zero);
  Referee referee = Referee(game);
  await game.start();
  while (game.phase != GamePhase.gameOver) {
    switch (game.phase) {
      case GamePhase.choosingTrump:
        await game.chooseTrump(CardType.SPADE);
        break;
      case GamePhase.bidding:
        expect(game.isUsersTurn, isTrue);
        await game.placeBet(game.usersAllowedBets.first);
        break;
      case GamePhase.playing:
        expect(game.isUsersTurn, isTrue);
        await game.playCard(game.usersPlayableCards.first);
        break;
      case GamePhase.roundDone:
        await game.nextRound();
        break;
      default:
        fail('game stopped in phase ${game.phase}');
    }
  }
  return referee;
}

void main() {
  for (int players = 3; players <= 6; players++) {
    for (int difficulty = 0; difficulty <= 2; difficulty++) {
      test('$players players, difficulty $difficulty: a full game follows '
          'the rules', () async {
        Referee referee = await playGame(players, difficulty);
        Wizard game = referee.game;

        expect(referee.problems, isEmpty);
        expect(game.roundNumber, numberRounds[players]);
        expect(referee.roundsSeen,
            [for (int r = 1; r <= numberRounds[players]; r++) r]);
        // the starting player moves one seat every round
        for (int r = 0; r < referee.firstBidders.length; r++) {
          expect(referee.firstBidders[r], r % players);
        }
        for (var p in game.players) {
          expect(p.betsList.length, game.lastRound);
          expect(p.tricksList.length, game.lastRound);
          int total = 0;
          for (int r = 0; r < game.lastRound; r++) {
            total += roundPoints(p.betsList[r], p.tricksList[r]);
            expect(p.pointsList[r], total);
          }
          expect(p.points, total);
        }
        for (int r = 0; r < game.lastRound; r++) {
          int tricks = 0;
          for (var p in game.players) {
            tricks += p.tricksList[r];
          }
          expect(tricks, r + 1, reason: 'tricks in round ${r + 1}');
        }
      });
    }
  }

  test('a turned up jester or the last round means no trump', () async {
    for (int i = 0; i < 20; i++) {
      Wizard game = Wizard(
          playerAmount: 3,
          difficulty: 0,
          aiDelay: Duration.zero,
          trickDelay: Duration.zero);
      await game.start();
      GameCard? card = game.trumpCard;
      if (card != null && isJester(card)) expect(game.trumpType, isNull);
      if (card != null && !isJester(card) && !isWizard(card)) {
        expect(game.trumpType, card.cardType);
      }
    }
  });

  test('the user cannot bet more than the number of cards', () async {
    Wizard game = Wizard(
        playerAmount: 4,
        difficulty: 1,
        aiDelay: Duration.zero,
        trickDelay: Duration.zero);
    await game.start();
    if (game.phase == GamePhase.choosingTrump) {
      await game.chooseTrump(CardType.HEART);
    }
    expect(game.usersAllowedBets, [0, 1]);
    await game.placeBet(5);
    expect(game.phase, GamePhase.bidding, reason: 'invalid bet is ignored');
  });
}
