import 'package:flutter/material.dart';
import '../model/product.dart'; 


class FavoriteService extends ChangeNotifier {
  static final FavoriteService _instance = FavoriteService._internal();
  factory FavoriteService() {
    return _instance;
  }
  FavoriteService._internal();

  final List<Product> _favoriteProducts = [];

  List<Product> get favorites => _favoriteProducts;

  void add(Product product) {
    if (!_favoriteProducts.contains(product)) {
      _favoriteProducts.add(product);
      notifyListeners();
    }
  }

  void remove(Product product) {
    _favoriteProducts.remove(product);
    notifyListeners();
  }

  bool isFavorite(Product product) {
    return _favoriteProducts.contains(product);
  }
}