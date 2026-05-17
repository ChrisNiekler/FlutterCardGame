import 'package:flutter/cupertino.dart';
import 'package:wizard/logic/gamecard.dart' as logic;
import 'package:wizard/logic/player.dart';
import 'package:wizard/logic/cardType.dart';

/*
This method sets the handcards of a (human)player/ai able to play if she/he is
allowed to play them.
 */
List<logic.GameCard> setAllowedToPlay(
    {@required Player player,
    @required bool wizardIsPlayed,
    @required CardType toServe}) {
  int n = 0;
  // if the toServe Value is NULL there is no card played yet
  List<logic.GameCard> hand = player.handCards;
  // else every card in the hand will be compared if it is from type
  // that is required
  hand.forEach(
    (crd) {
      CardType type = crd.cardType;
      if (type == toServe) {
        crd.allowedToPlay = true;
        n++;
      } else if (type == CardType.WIZARD || type == CardType.JESTER) {
        crd.allowedToPlay = true;
      }
    },
  );
  if (n == 0 || wizardIsPlayed) {
    // if no card is from the required type
    // of if a wizard was played
    // any card can be played
    hand.forEach(
      (crd) {
        crd.allowedToPlay = true;
      },
    );
  }
  print('cards are successfully marked as playable or not');
  return hand;
}

/*
This method returns the cardType which has to be served in the trick.
 */
CardType determineToServe(
    {@required CardType toServe, @required List<logic.GameCard> playedCards}) {
  String temp;
  return null;
}
