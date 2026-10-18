import 'package:flutter/material.dart';
import 'package:wizard/homepage.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return new MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: new ThemeData(
          useMaterial3: false,
          primarySwatch: Colors.lightGreen,
        ),
        home: new HomePage());
  }
}
