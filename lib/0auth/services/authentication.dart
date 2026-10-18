import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wizard/0auth/models/user.dart' as model;

import 'database.dart';

abstract class BaseAuth {

  Future<String?> signIn(String email, String password);

  Future signUp(String email, String password);

  Future<User?> getCurrentUser();

  Future<void> sendEmailVerification();

  Future<void> signOut();

  Future<bool> isEmailVerified();
}

class Auth implements BaseAuth {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // create user obj based on firebase user
  model.User? _userFromFirebaseUser(User? user) {
    if (user == null) return null;
    String username = getUsername(user.email!);
    return model.User(uid: user.uid, username: username);
  }

  String getUsername(String email) {
    int end = email.indexOf("@");
    return email.substring(0, end);
  }

  // sign in with email and password
  Future<String?> signIn(String email, String password) async {
    try {

      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
          email: email, password: password);
      User? user = result.user;

      return user?.uid;

    } catch (error) {
      print(error.toString());
      return null;
    }

  }

  // register with email and password
  Future<model.User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _firebaseAuth.createUserWithEmailAndPassword(
          email: email, password: password);

      User user = result.user!;

      String username = getUsername(user.email!);

      // create a new document for the user with the uid
      await DatabaseService(uid: user.uid).updateScoreData(username, 0);

      return _userFromFirebaseUser(user);
    } catch (error) {
      print(error.toString());
      return null;
    }

  }

  Future<User?> getCurrentUser() async {
    return _firebaseAuth.currentUser;
  }

  Future<void> signOut() async {
    return _firebaseAuth.signOut();
  }

  Future<void> sendEmailVerification() async {
    await _firebaseAuth.currentUser?.sendEmailVerification();
  }

  Future<bool> isEmailVerified() async {
    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

}
