import 'package:wizard/logic/gamecard.dart';
import 'package:wizard/logic/cardType.dart';

/*
The rules of a single trick, written as plain functions so they can be tested
without running a whole game. Cards in a trick are always in the order in
which they were played.
 */

bool isWizard(GameCard card) => card.cardType == CardType.WIZARD;

bool isJester(GameCard card) => card.cardType == CardType.JESTER;

/*
Returns the suit that has to be followed in this trick, or null if every card
may be played. That is the case when nothing (or only jesters) has been played
yet, or when the first card that is not a jester is a wizard.
 */
CardType? suitToFollow(List<GameCard> trick) {
  for (GameCard card in trick) {
    if (isJester(card)) continue;
    if (isWizard(card)) return null;
    return card.cardType;
  }
  return null;
}

/*
Returns the cards of the hand which may be played into the given trick.
Wizards and jesters may always be played. Other cards have to follow suit if
the player holds a card of that suit.
 */
List<GameCard> playableCards(List<GameCard> hand, List<GameCard> trick) {
  CardType? suit = suitToFollow(trick);
  if (suit == null || !hand.any((card) => card.cardType == suit)) {
    return List.of(hand);
  }
  return hand
      .where((card) =>
          card.cardType == suit || isWizard(card) || isJester(card))
      .toList();
}

/*
Returns the index (in play order) of the card that wins the trick.
- the first wizard wins
- if only jesters were played, the first jester wins
- otherwise the highest trump wins, or if there is no trump in the trick the
  highest card of the suit that had to be followed
 */
int trickWinnerIndex(List<GameCard> trick, CardType? trump) {
  int wizard = trick.indexWhere(isWizard);
  if (wizard != -1) return wizard;

  CardType? suit = suitToFollow(trick);
  if (suit == null) return 0; // only jesters

  int best = -1;
  for (int i = 0; i < trick.length; i++) {
    GameCard card = trick[i];
    if (isJester(card)) continue;
    if (best == -1) {
      best = i;
      continue;
    }
    if (_beats(card, trick[best], suit, trump)) best = i;
  }
  return best;
}

bool _beats(GameCard card, GameCard current, CardType suit, CardType? trump) {
  bool cardIsTrump = trump != null && card.cardType == trump;
  bool currentIsTrump = trump != null && current.cardType == trump;
  if (cardIsTrump != currentIsTrump) return cardIsTrump;
  if (card.cardType != current.cardType) {
    // neither is trump, only the suit that has to be followed counts
    return card.cardType == suit && current.cardType != suit;
  }
  return card.value > current.value;
}

/*
Returns the bets a player may announce. The last bidder may not bet a number
that makes the sum of all bets equal the number of cards in the round, so
that at least one player has to miss.
 */
List<int> allowedBets(int roundNumber, int otherBets, bool lastBidder) {
  List<int> bets = [];
  for (int bet = 0; bet <= roundNumber; bet++) {
    if (lastBidder && otherBets + bet == roundNumber) continue;
    bets.add(bet);
  }
  return bets;
}

/*
Points for one round: 20 for the right bet plus 10 per trick,
otherwise minus 10 for every trick the bet was off.
 */
int roundPoints(int bet, int tricks) {
  if (bet == tricks) return 20 + 10 * tricks;
  return -10 * (bet - tricks).abs();
}
