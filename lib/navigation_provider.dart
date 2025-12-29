import 'package:flutter/material.dart';

class NavigationProvider with ChangeNotifier {
  // Default to the Beranda page, which is at index 1
  int _selectedIndex = 1;

  int get selectedIndex => _selectedIndex;

  void setIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}
