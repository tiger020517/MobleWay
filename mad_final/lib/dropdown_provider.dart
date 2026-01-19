import 'package:flutter/material.dart';

class DropDownProvider with ChangeNotifier {
   
  String _selectedSortOption = 'Newest First';
  String _sortField = 'created';
  bool _isDescending = true;

   
  final Map<String, Map<String, dynamic>> _sortOptions = {
    'Newest First': {'field': 'created', 'descending': true},
    'Price: Low to High': {'field': 'price', 'descending': false},
    'Price: High to Low': {'field': 'price', 'descending': true},
  };

   
  String get selectedSortOption => _selectedSortOption;
  String get sortField => _sortField;
  bool get isDescending => _isDescending;
  Map<String, Map<String, dynamic>> get sortOptions => _sortOptions;

   
  void setSortOption(String? newValue) {
    if (newValue != null && _sortOptions.containsKey(newValue)) {
      _selectedSortOption = newValue;
      _sortField = _sortOptions[newValue]!['field'];
      _isDescending = _sortOptions[newValue]!['descending'];
      notifyListeners();  
    }
  }
}