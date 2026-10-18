import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:wizard/0auth/models/score.dart';
import 'package:wizard/0auth/pages/root_page.dart';
import 'package:wizard/0auth/services/authentication.dart';
import 'package:provider/provider.dart';

import '0auth/services/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return StreamProvider<List<Score>>.value(
        value: DatabaseService().score,
        initialData: [],
      child: new MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: new ThemeData(
            useMaterial3: false,
            primarySwatch: Colors.lightGreen,
          ),
          home: new RootPage(auth: new Auth())),
    );
  }
}
