import 'package:flutter/material.dart';

class MenuViewModel extends ChangeNotifier {
  int _selectedIndex = 0;
  int _selectedSubIndex = -1;

  int get selectedIndex => _selectedIndex;
  int get selectedSubIndex => _selectedSubIndex;

  void selectIndex(int index) {
    _selectedIndex = index;
    _selectedSubIndex = -1; // reset sub
    notifyListeners();
  }

  void selectSubIndex(int subIndex) {
    _selectedSubIndex = subIndex;
    notifyListeners();
  }
}
