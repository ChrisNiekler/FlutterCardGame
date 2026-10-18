import 'package:test/test.dart';
import 'package:wizard/logic/cardType.dart';
import 'package:wizard/logic/gamecard.dart';
import 'package:wizard/logic/wizardTrick.dart';

GameCard heart(int v) => GameCard(CardType.HEART, v);
GameCard spade(int v) => GameCard(CardType.SPADE, v);
GameCard club(int v) => GameCard(CardType.CLUB, v);
GameCard wizard() =>
    GameCard(CardType.WIZARD, 14, passiveType: CardType.CLUB);
GameCard jester() =>
    GameCard(CardType.JESTER, 0, passiveType: CardType.CLUB);

void main() {
  group('suitToFollow', () {
    test('nothing played yet: free', () {
      expect(suitToFollow([]), isNull);
    });
    test('first card sets the suit', () {
      expect(suitToFollow([heart(3), spade(9)]), CardType.HEART);
    });
    test('a led jester lets the next card set the suit', () {
      expect(suitToFollow([jester()]), isNull);
      expect(suitToFollow([jester(), spade(2), heart(5)]), CardType.SPADE);
    });
    test('a led wizard frees everyone', () {
      expect(suitToFollow([wizard(), heart(5)]), isNull);
      expect(suitToFollow([jester(), wizard(), heart(5)]), isNull);
    });
  });

  group('playableCards', () {
    test('must follow suit, wizards and jesters always allowed', () {
      var w = wizard(), j = jester(), h = heart(4), s = spade(7);
      expect(playableCards([w, j, h, s], [heart(9)]), [w, j, h]);
    });
    test('without the suit any card may be played', () {
      var hand = [spade(7), club(2)];
      expect(playableCards(hand, [heart(9)]), hand);
    });
    test('leading: any card', () {
      var hand = [spade(7), heart(2), jester()];
      expect(playableCards(hand, []), hand);
    });
  });

  group('trickWinnerIndex', () {
    test('highest card of the led suit wins without trump', () {
      expect(trickWinnerIndex([heart(5), heart(11), spade(13)], null), 1);
    });
    test('off-suit cards never win', () {
      expect(trickWinnerIndex([heart(5), spade(13)], CardType.CLUB), 0);
    });
    test('trump beats the led suit', () {
      expect(
          trickWinnerIndex([heart(13), club(2), heart(12)], CardType.CLUB), 1);
    });
    test('higher trump beats lower trump', () {
      expect(
          trickWinnerIndex([club(4), heart(13), club(9)], CardType.CLUB), 2);
    });
    test('the first wizard wins', () {
      expect(trickWinnerIndex([heart(13), wizard(), wizard()], CardType.HEART),
          1);
    });
    test('jesters lose, unless only jesters are played', () {
      expect(trickWinnerIndex([jester(), heart(2)], CardType.CLUB), 1);
      expect(trickWinnerIndex([jester(), jester(), jester()], null), 0);
    });
    test('after a led jester the next card sets the suit', () {
      expect(trickWinnerIndex([jester(), spade(2), heart(13)], null), 1);
    });
  });

  group('allowedBets', () {
    test('0 up to the number of cards', () {
      expect(allowedBets(1, 0, false), [0, 1]);
      expect(allowedBets(3, 5, false), [0, 1, 2, 3]);
    });
    test('the last bidder may not make the sum equal the cards', () {
      expect(allowedBets(3, 1, true), [0, 1, 3]);
      expect(allowedBets(1, 0, true), [0]);
      expect(allowedBets(2, 4, true), [0, 1, 2]);
    });
  });

  group('roundPoints', () {
    test('right bet: 20 plus 10 per trick', () {
      expect(roundPoints(0, 0), 20);
      expect(roundPoints(3, 3), 50);
    });
    test('wrong bet: minus 10 per trick off', () {
      expect(roundPoints(1, 3), -20);
      expect(roundPoints(2, 0), -20);
    });
  });
}
