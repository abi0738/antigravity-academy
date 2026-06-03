import 'package:flutter/material.dart';

class UIProvider extends ChangeNotifier {
  int _studentSelectedIndex = 0;
  int _instructorSelectedIndex = 0;
  int _adminSelectedIndex = 0;

  int get studentSelectedIndex => _studentSelectedIndex;
  int get instructorSelectedIndex => _instructorSelectedIndex;
  int get adminSelectedIndex => _adminSelectedIndex;

  void setStudentIndex(int idx) {
    _studentSelectedIndex = idx;
    notifyListeners();
  }

  void setInstructorIndex(int idx) {
    _instructorSelectedIndex = idx;
    notifyListeners();
  }

  void setAdminIndex(int idx) {
    _adminSelectedIndex = idx;
    notifyListeners();
  }

  void resetAll() {
    _studentSelectedIndex = 0;
    _instructorSelectedIndex = 0;
    _adminSelectedIndex = 0;
    notifyListeners();
  }
}
