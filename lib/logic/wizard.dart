import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:wizard/application/backend/playersUI.dart';
import 'package:wizard/logic/gamecard.dart';
import 'package:wizard/logic/player.dart';
import 'package:wizard/logic/deck.dart';
import 'package:wizard/logic/cardType.dart';
import 'package:wizard/logic/wizardTrick.dart';

const List<int> numberRounds = [0, 0, 0, 20, 15, 12, 10];

// the human player always sits on seat 0
const int human = 0;

enum GamePhase {
  // a wizard was turned up and the dealer has to choose the trump
  choosingTrump,
  bidding,
  playing,
  // all cards of a trick are on the table, the winner is shown
  trickDone,
  roundDone,
  gameOver,
}

/*
  This is the logic of the game, here is where everything of the backend
  happens. The game is a state machine: the computer players take their turns
  on their own (with a short delay so the user can follow), and whenever it is
  the user's turn the game waits for one of the public methods (chooseTrump,
  placeBet, playCard, nextRound) to be called.
  Listeners are notified after every change.
 */
class Wizard extends ChangeNotifier {
  final int playerAmount;
  final int difficulty;
  late final List<Player> players;
  late final int lastRound;

  // pauses so the user can follow what the computer players do
  final Duration aiDelay;
  final Duration trickDelay;

  GamePhase phase = GamePhase.bidding;
  int roundNumber = 0;
  late int dealer;
  // whose turn it is while bidding or playing
  late int currentPlayer;

  Deck _deck = Deck();
  GameCard? trumpCard;
  CardType? trumpType;

  // the cards of the current trick, in the order they were played
  List<GameCard> trickCards = [];
  List<int> trickSeats = [];
  // the card every seat has played into the current trick
  late List<GameCard?> tableCards;
  // seat of the winner of the last completed trick
  int? trickWinner;
  // cards of the completed tricks in this round (the KI uses them)
  List<GameCard> alreadyPlayedCards = [];

  bool _disposed = false;

  Wizard(
      {required this.playerAmount,
      required this.difficulty,
      this.aiDelay = const Duration(milliseconds: 600),
      this.trickDelay = const Duration(milliseconds: 1500)}) {
    players = createPlayers(playerAmount, difficulty);
    players[human].name = 'You';
    lastRound = numberRounds[playerAmount];
    // the last seat deals the first round, so the user starts the game
    dealer = playerAmount - 1;
    tableCards = List<GameCard?>.filled(playerAmount, null);
  }

  Player get user => players[human];

  int get firstBidder => (dealer + 1) % playerAmount;

  bool get isUsersTurn =>
      currentPlayer == human &&
      (phase == GamePhase.bidding || phase == GamePhase.playing);

  // the sum of all bets placed in this round so far
  int get betsNumber {
    int sum = 0;
    for (Player player in players) {
      if (player.betsList.length == roundNumber) sum += player.bet;
    }
    return sum;
  }

  bool hasBet(int seat) => players[seat].betsList.length == roundNumber;

  // the bets the user may announce right now
  List<int> get usersAllowedBets =>
      allowedBets(roundNumber, betsNumber, dealer == human);

  // the cards of the user's hand which may be played right now
  List<GameCard> get usersPlayableCards => isUsersTurn &&
          phase == GamePhase.playing
      ? playableCards(user.handCards, trickCards)
      : [];

  CardType? get usersSuitToFollow => suitToFollow(trickCards);

  // total points of a player after the last finished round
  int totalPoints(int seat) =>
      players[seat].pointsList.isEmpty ? 0 : players[seat].pointsList.last;

  // the seats with the most points
  List<int> get leaders {
    int best = players.map((p) => p.points).reduce(max);
    return [
      for (int i = 0; i < playerAmount; i++)
        if (players[i].points == best) i
    ];
  }

  // PUBLIC ACTIONS ----------------------------------------------------------

  Future<void> start() => _startRound();

  Future<void> chooseTrump(CardType suit) async {
    if (phase != GamePhase.choosingTrump || dealer != human) return;
    trumpType = suit;
    currentPlayer = firstBidder;
    await _bidding();
  }

  Future<void> placeBet(int bet) async {
    if (!isUsersTurn || phase != GamePhase.bidding) return;
    if (!usersAllowedBets.contains(bet)) return;
    _setBet(human, bet);
    currentPlayer = _next(currentPlayer);
    await _bidding();
  }

  Future<void> playCard(GameCard card) async {
    if (!usersPlayableCards.contains(card)) return;
    await _play(human, card);
  }

  Future<void> nextRound() async {
    if (phase != GamePhase.roundDone) return;
    dealer = _next(dealer);
    await _startRound();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // GAME FLOW ---------------------------------------------------------------

  Future<void> _startRound() async {
    roundNumber++;
    _deck = Deck();
    trickCards = [];
    trickSeats = [];
    tableCards = List<GameCard?>.filled(playerAmount, null);
    trickWinner = null;
    alreadyPlayedCards = [];
    for (Player player in players) {
      player.handCards = [];
      player.playableHandCards = [];
      player.tricks = 0;
      player.bet = 0;
      player.firstPlayer = false;
      player.lastPlayer = false;
    }
    players[firstBidder].firstPlayer = true;
    players[dealer].lastPlayer = true;

    // deal, starting left of the dealer
    for (int i = 0; i < roundNumber; i++) {
      for (int j = 1; j <= playerAmount; j++) {
        players[(dealer + j) % playerAmount].addCard(_deck);
      }
    }

    // turn up the trump card, in the last round there is none left
    trumpCard = _deck.isNotEmpty() ? _deck.takeCard() : null;
    GameCard? turnedUp = trumpCard;
    if (turnedUp == null || isJester(turnedUp)) {
      trumpType = null;
    } else if (isWizard(turnedUp)) {
      trumpType = null;
      phase = GamePhase.choosingTrump;
      currentPlayer = dealer;
      _notify();
      if (dealer == human) return; // wait for chooseTrump()
      await _pause(aiDelay);
      if (_disposed) return;
      trumpType = players[dealer].pickTrumpCard() ??
          CardType.values[Random().nextInt(4)];
    } else {
      trumpType = turnedUp.cardType;
    }

    currentPlayer = firstBidder;
    await _bidding();
  }

  Future<void> _bidding() async {
    phase = GamePhase.bidding;
    while (!hasBet(currentPlayer)) {
      _notify();
      if (currentPlayer == human) return; // wait for placeBet()
      await _pause(aiDelay);
      if (_disposed) return;
      Player ai = players[currentPlayer];
      ai.putBet(roundNumber, betsNumber,
          trump: trumpType,
          alreadyPlayedCards: alreadyPlayedCards,
          playedCards: trickCards,
          playerNumber: playerAmount,
          firstPlayer: ai.firstPlayer);
      _setBet(currentPlayer, _validBet(currentPlayer, ai.bet));
      currentPlayer = _next(currentPlayer);
    }
    // everyone has bet, the first bidder leads the first trick
    phase = GamePhase.playing;
    currentPlayer = firstBidder;
    await _playing();
  }

  Future<void> _playing() async {
    while (phase == GamePhase.playing) {
      _notify();
      if (currentPlayer == human) return; // wait for playCard()
      await _pause(aiDelay);
      if (_disposed) return;
      await _play(currentPlayer, _aiChoosesCard(currentPlayer));
    }
  }

  Future<void> _play(int seat, GameCard card) async {
    Player player = players[seat];
    player.handCards.remove(card);
    trickCards.add(card);
    trickSeats.add(seat);
    tableCards[seat] = card;

    if (trickCards.length < playerAmount) {
      currentPlayer = _next(seat);
      await _playing();
      return;
    }

    // the trick is complete
    int winner = trickSeats[trickWinnerIndex(trickCards, trumpType)];
    players[winner].tricks++;
    trickWinner = winner;
    phase = GamePhase.trickDone;
    _notify();
    await _pause(trickDelay);
    if (_disposed) return;

    alreadyPlayedCards.addAll(trickCards);
    trickCards = [];
    trickSeats = [];
    tableCards = List<GameCard?>.filled(playerAmount, null);

    if (user.handCards.isEmpty) {
      _endRound();
      return;
    }
    trickWinner = null;
    phase = GamePhase.playing;
    currentPlayer = winner; // the winner leads the next trick
    await _playing();
  }

  void _endRound() {
    for (Player player in players) {
      player.tricksList.add(player.tricks);
      player.points += roundPoints(player.bet, player.tricks);
      player.pointsList.add(player.points);
    }
    phase = roundNumber == lastRound ? GamePhase.gameOver : GamePhase.roundDone;
    _notify();
  }

  // HELPERS -----------------------------------------------------------------

  int _next(int seat) => (seat + 1) % playerAmount;

  void _setBet(int seat, int bet) {
    players[seat].bet = bet;
    players[seat].betsList.add(bet);
  }

  // makes sure a computer player's bet follows the rules
  int _validBet(int seat, int bet) {
    List<int> allowed =
        allowedBets(roundNumber, betsNumber, seat == dealer);
    if (allowed.contains(bet)) return bet;
    // take the allowed bet closest to what the computer wanted
    allowed.sort((a, b) => (a - bet).abs().compareTo((b - bet).abs()));
    return allowed.first;
  }

  GameCard _aiChoosesCard(int seat) {
    Player ai = players[seat];
    List<GameCard> playable = playableCards(ai.handCards, trickCards);
    for (GameCard card in ai.handCards) {
      card.allowedToPlay = playable.contains(card);
    }
    ai.playableHandCards = playable;
    GameCard? highest = trickCards.isEmpty
        ? null
        : trickCards[trickWinnerIndex(trickCards, trumpType)];
    GameCard card = ai.playCard(0,
        trump: trumpType,
        foe: trickCards.isEmpty ? null : trickCards.last,
        roundNumber: roundNumber,
        playerNumber: playerAmount,
        alreadyPlayedCards: alreadyPlayedCards,
        playedCards: trickCards,
        highestCard: highest);
    // never let a computer player break the rules
    return playable.contains(card) ? card : playable.first;
  }

  Future<void> _pause(Duration duration) =>
      duration == Duration.zero ? Future.value() : Future.delayed(duration);

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
