import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:wizard/gamepage.dart';

final Map<int, Widget> difficulties = const <int, Widget>{
  0: Text('easy'),
  1: Text('normal'),
  2: Text('crazy'),
};

/*
This class is for the homepage of the game, in which the user can start or
resume a game or look up his score from the database.
 */
class HomePage extends StatefulWidget {
  HomePage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => new _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int difficulty = 0;

  //need to pass it to backendInit.dart
  int playerAmount(int amount) {
    return amount;
  }

  /*
  This widget is the homepage on which everything is shown.
   */
  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Hero(
              tag: "hero",
              child: new Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  new Container(
                    height: 220.0,
                    width: 220.0,
                    decoration: new BoxDecoration(
                        borderRadius: new BorderRadius.circular(20.0),
                        color: Color(0xFFB4202A)),
                  ),
                  new Container(
                      height: 200.0,
                      width: 200.0,
                      decoration: new BoxDecoration(
                        borderRadius: new BorderRadius.circular(10.0),
                      ),
                      child: new Image.asset("images/logo/wizard-icon.png"))
                ],
              ),
            ),
            new Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: new Text(
                    "Wizard",
                    style: new TextStyle(fontSize: 30.0),
                  ),
                )
              ],
            ),
            new Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                        left: 20.0, right: 20.0, top: 10.0),
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            // return object of type Dialog
                            return choosePlayerNumberDialog(context);
                          },
                        );
                      },
                      child: new Container(
                          alignment: Alignment.center,
                          height: 60.0,
                          decoration: new BoxDecoration(
                              color: Colors.blueGrey,
                              borderRadius: new BorderRadius.circular(9.0)),
                          child: new Text("New Game",
                              style: new TextStyle(
                                  fontSize: 20.0, color: Colors.white))),
                    ),
                  ),
                )
              ],
            ),
            new Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                        left: 20.0, right: 20.0, top: 10.0),
                    child: GestureDetector(
                      onTap: () => exit(0),
                      child: new Container(
                          alignment: Alignment.center,
                          height: 60.0,
                          decoration: new BoxDecoration(
                              color: Colors.blueGrey,
                              borderRadius: new BorderRadius.circular(9.0)),
                          child: new Text("Quit",
                              style: new TextStyle(
                                  fontSize: 20.0, color: Colors.white))),
                    ),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  /*
  This dialog asks the humanplayer against how many players she/he wants to
  compete in the game.
   */
  AlertDialog choosePlayerNumberDialog(BuildContext context) {
    return AlertDialog(
      title: new Text("How many players"),
      content: Container(
        height: 300,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            /*
            With this widget the player is able to chose the difficulty of the
            computer players. On default it is the lowest difficulty (0).
             */
            new CupertinoSegmentedControl<int>(
              children: difficulties,
              onValueChanged: (int val) {
                setState(() {
                  difficulty = val;
                });
              },
              borderColor: Colors.black,
              unselectedColor: Colors.lightBlueAccent,
              selectedColor: Colors.blueAccent,
              pressedColor: Colors.grey,
            ),

            new ElevatedButton(
              child: new Text(
                "3 Players",
                style: TextStyle(color: Colors.black26),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => GamePage(
                          amountPlayers: 3,
                          difficulty: difficulty)),
                );
              },
            ),
            new ElevatedButton(
              child: new Text(
                "4 Players",
                style: TextStyle(color: Colors.black26),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => GamePage(
                          amountPlayers: 4,
                          difficulty: difficulty)),
                );
              },
            ),
            new ElevatedButton(
              child: new Text(
                "5 Players",
                style: TextStyle(color: Colors.black26),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => GamePage(
                          amountPlayers: 5,
                          difficulty: difficulty)),
                );
              },
            ),
            new ElevatedButton(
              child: new Text(
                "6 Players",
                style: TextStyle(color: Colors.black26),
              ),
              onPressed: () {
                print("6");
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => GamePage(
                          amountPlayers: 6,
                          difficulty: difficulty)),
                );
              },
            ),

            new ElevatedButton(
              child: new Text(
                "Close",
                style: TextStyle(color: Colors.black26),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
