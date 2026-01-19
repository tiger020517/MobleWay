import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginProvider with ChangeNotifier {
  String _appBarTitle = 'SHRINE'; // 
  String get appBarTitle => _appBarTitle;

  LoginProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        _appBarTitle = 'SHRINE';
      } else if (user.isAnonymous) {
        _appBarTitle = 'Welcome Guest!';
      } else {
        _appBarTitle = 'Welcome ${user.displayName ?? 'User'}!';
      }
      notifyListeners();  
    });
  }
}