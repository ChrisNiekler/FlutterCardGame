import 'dart:io';
import 'package:flutter/material.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/gamepage.dart';

const Map<int, String> difficulties = {0: 'easy', 1: 'normal', 2: 'crazy'};

/*
This class is for the homepage of the game, from which the user can start a
new game or quit.
 */
class HomePage extends StatefulWidget {
  HomePage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => new _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // the settings of the last game are preselected for the next one
  int difficulty = 0;
  int players = 4;

  @override
  Widget build(BuildContext context) {
    TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      body: Container(
        decoration: feltBackground,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Hero(tag: 'hero', child: _logo()),
                    const SizedBox(height: 20),
                    Text('Wizard',
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('The game of tricks and bets',
                        textAlign: TextAlign.center,
                        style: text.bodyLarge?.copyWith(color: Colors.white70)),
                    const SizedBox(height: 48),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56)),
                      onPressed: _newGame,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('New Game',
                          style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56)),
                      onPressed: () => exit(0),
                      icon: const Icon(Icons.exit_to_app),
                      label: const Text('Quit', style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _logo() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFB4202A),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
                color: Colors.black54, blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset("images/logo/wizard-icon.png",
              width: 160, height: 160),
        ),
      ),
    );
  }

  /*
  This dialog asks the user how strong the computer players should be and
  against how many players she/he wants to compete.
   */
  Future<void> _newGame() async {
    bool? start = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New game'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Difficulty', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (var entry in difficulties.entries)
                    ButtonSegment(value: entry.key, label: Text(entry.value)),
                ],
                selected: {difficulty},
                onSelectionChanged: (selection) =>
                    setDialogState(() => difficulty = selection.first),
              ),
              const SizedBox(height: 20),
              Text('Players', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (int amount = 3; amount <= 6; amount++)
                    ButtonSegment(value: amount, label: Text('$amount')),
                ],
                selected: {players},
                onSelectionChanged: (selection) =>
                    setDialogState(() => players = selection.first),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
    if (start != true || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) =>
              GamePage(amountPlayers: players, difficulty: difficulty)),
    );
  }
}
