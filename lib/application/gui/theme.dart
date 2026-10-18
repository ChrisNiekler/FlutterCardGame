import 'package:flutter/material.dart';
import 'package:wizard/logic/cardType.dart';
import 'package:wizard/logic/gamecard.dart';

// the colors of the card table
const Color feltLight = Color(0xFF1F6E43);
const Color felt = Color(0xFF14532D);
const Color feltDark = Color(0xFF0A3320);
const Color gold = Color(0xFFF2C14E);
const Color madeBet = Color(0xFF7BD88F);
const Color missedBet = Color(0xFFFF8A80);

ThemeData wizardTheme() {
  ColorScheme scheme =
      ColorScheme.fromSeed(seedColor: felt, brightness: Brightness.dark)
          .copyWith(
    primary: gold,
    onPrimary: const Color(0xFF3B2A00),
    surface: const Color(0xFF12301F),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: feltDark,
    // the selected option has to stand out clearly
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: gold,
        selectedForegroundColor: scheme.onPrimary,
      ),
    ),
  );
}

// the green felt that is used as background on every screen
const BoxDecoration feltBackground = BoxDecoration(
  gradient: RadialGradient(
    colors: [feltLight, felt, feltDark],
    stops: [0.0, 0.55, 1.0],
    radius: 1.2,
  ),
);

// written out, because Android draws the ♣♦♥♠ symbols as emojis
String suitName(CardType suit) {
  switch (suit) {
    case CardType.CLUB:
      return 'Clubs';
    case CardType.DIAMOND:
      return 'Diamonds';
    case CardType.HEART:
      return 'Hearts';
    case CardType.SPADE:
      return 'Spades';
    case CardType.WIZARD:
      return 'Wizard';
    case CardType.JESTER:
      return 'Jester';
  }
}

// the name of a card for screen readers, e.g. "9 of Diamonds"
String cardName(GameCard card) {
  if (card.cardType == CardType.WIZARD) return 'Wizard';
  if (card.cardType == CardType.JESTER) return 'Jester';
  return '${card.value} of ${suitName(card.cardType)}';
}

// colors that are readable on the dark felt
Color suitColor(CardType suit) =>
    suit == CardType.HEART || suit == CardType.DIAMOND
        ? const Color(0xFFFF6B6B)
        : Colors.white;
