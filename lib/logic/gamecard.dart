import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:wizard/logic/cardType.dart';

class GameCard {
  CardType cardType;
  CardType? passiveType;
  int value;
  late String card;
  bool allowedToPlay = false;
  // clubs (♣), diamonds (♦), hearts (♥) and spades (♠)

  String typeToString() {
    return CardTypeHelper.getValue(cardType);
  }

  GameCard(this.cardType, this.value, {this.passiveType}) {
    String icon = '';
    this.card = this.typeToString();

    if (this.card == 'SPADE') {
      icon = '   (♠)';
    } else if (this.card == 'CLUB') {
      icon = '    (♣)';
    } else if (this.card == 'HEART') {
      icon = '   (♥)';
    } else if (this.card == 'DIAMOND') {
      icon = ' (♦)';
    } else if (this.card == 'WIZARD') {
      icon = '  (🧙)';
    } else if (this.card == 'JESTER') {
      icon = '  (🤡)';
    }
    this.card += icon;
    if (this.cardType != CardType.JESTER && this.cardType != CardType.WIZARD) {
      this.card += value.toString();
    }
  }
  GameCard compare(GameCard foe, CardType? trump) {
    if (foe.value == 14)
      return foe;
    else if (this.value == 14)
      return this;
    else if (foe.value == 0 && this.value != 0)
      return this;
    else if (this.cardType == trump && foe.cardType != trump)
      return this;
    else if (this.cardType == foe.cardType && this.value > foe.value)
      return this;
    else
      return foe;
  }

  @override
  String toString() {
    /*this will return a string that is equal to the images, wizards will return
    i.e. 14spades, jesters will return i.e. 0hearts*/
    final passiveType = this.passiveType;
    if (passiveType == null) {
      return ('$value' + CardTypeHelper.getValue(cardType) + 's').toLowerCase();
    } else
      return ('$value' + CardTypeHelper.getValue(passiveType) + 's')
          .toLowerCase();
  }

  Widget playerCardsWidget() {
    return Container(
      child: Image.asset("images/cards/${toString()}.png"),
    );
  }
}
