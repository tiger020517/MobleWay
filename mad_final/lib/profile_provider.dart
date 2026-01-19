import 'package:flutter/material.dart';

class ProfileProvider with ChangeNotifier {
  bool _isEditing = false;
  late TextEditingController statusController;

  ProfileProvider() {
    statusController = TextEditingController();
  }

  bool get isEditing => _isEditing;

  void startEditing(String currentStatus) {
    _isEditing = true;
    statusController.text = currentStatus;  
    notifyListeners();
  }

  void saveEditing() {
    _isEditing = false;
    notifyListeners();
  }

  void cancelEditing() {
    _isEditing = false;
    notifyListeners();
  }
}