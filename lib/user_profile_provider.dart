import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/user_profile.dart';

class UserProfileProvider with ChangeNotifier {
  UserProfile _userProfile = UserProfile(
    name: 'Pengguna Baru',
    email: 'pengguna.baru@example.com',
    age: '25',
    height: '170',
    weight: '65',
  );

  bool _isLoggedIn = false;
  bool _isLoading = true;

  UserProfile get userProfile => _userProfile;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;

  UserProfileProvider() {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _userProfile = UserProfile(
      name: prefs.getString('name') ?? 'Pengguna Baru',
      email: prefs.getString('email') ?? 'pengguna.baru@example.com',
      age: prefs.getString('age') ?? '25',
      height: prefs.getString('height') ?? '170',
      weight: prefs.getString('weight') ?? '65',
    );
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('name', _userProfile.name);
    prefs.setString('email', _userProfile.email);
    prefs.setString('age', _userProfile.age);
    prefs.setString('height', _userProfile.height);
    prefs.setString('weight', _userProfile.weight);
    prefs.setBool('isLoggedIn', _isLoggedIn);
  }

  void updateProfile(UserProfile newUserProfile) {
    _userProfile = newUserProfile;
    _saveProfile();
    notifyListeners();
  }

  void login(String email, String password) {
    // The credentials have already been verified in the LoginScreen.
    // This function simply updates the state to reflect that the user is logged in.
    _isLoggedIn = true;
    _saveProfile();
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _saveProfile();
    notifyListeners();
  }
}
