import 'package:flutter/material.dart';

class UserModel with ChangeNotifier {
  bool _isLoggedIn = false;
  String? _username;
  String? _email;


  UserModel() {
    _initializeUser();
  }

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;
  String? get email => _email;

  Future<void> _initializeUser() async {
    // Initialize user data from local storage or network request
    // Example:
    // _username = await SharedPreferences.getInstance().getString('username');
    // _email = await SharedPreferences.getInstance().getString('email');
    // _isLoggedIn = _username != null;
    notifyListeners();
  }

  void logIn(String username, String email) {
    _isLoggedIn = true;
    _username = username;
    _email = email;
    // Save to local storage if necessary
    notifyListeners();
  }

  void logOut() {
    _isLoggedIn = false;
    _username = '';
    _email = '';
    // Clear local storage if necessary
    notifyListeners();
  }
}