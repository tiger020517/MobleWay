import 'package:flutter/material.dart';

class WishlistProvider with ChangeNotifier {
  final Set<String> _productIDs = {};

  Set<String> get productIDs => _productIDs;

  bool isAdded(String productID) {
    return _productIDs.contains(productID);
  }

  void toggleWishlist(String productID) {
    if (isAdded(productID)) {
      _productIDs.remove(productID);
    } else {
      _productIDs.add(productID);
    }
    
    notifyListeners();
  }
  void clearWishlist() {
    _productIDs.clear();
    notifyListeners();
  }
}