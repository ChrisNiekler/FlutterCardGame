import 'package:flutter/material.dart';
import 'package:wizard/application/gui/theme.dart';
import 'package:wizard/homepage.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return new MaterialApp(
        title: 'Wizard',
        debugShowCheckedModeBanner: false,
        theme: wizardTheme(),
        home: new HomePage());
  }
}
