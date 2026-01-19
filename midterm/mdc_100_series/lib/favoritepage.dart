import 'package:flutter/material.dart';
import 'favorite.dart';
import '../model/product.dart';

class FavoriteHotelsPage extends StatefulWidget {
  const FavoriteHotelsPage({super.key});

  @override
  State<FavoriteHotelsPage> createState() => _FavoriteHotelsPageState();
}

class _FavoriteHotelsPageState extends State<FavoriteHotelsPage> {
  final FavoriteService _favoriteService = FavoriteService();
  late List<Product> _favoriteProducts;

  @override
  void initState() {
    super.initState();
    _favoriteProducts = _favoriteService.favorites;
    _favoriteService.addListener(_updateFavorites);
  }

  @override
  void dispose() {
    _favoriteService.removeListener(_updateFavorites);
    super.dispose();
  }

  void _updateFavorites() {
    setState(() {
      _favoriteProducts = _favoriteService.favorites;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Hotels'),
      ),
      body: ListView.builder(
        itemCount: _favoriteProducts.length,
        itemBuilder: (context, index) {
          final product = _favoriteProducts[index];
          return Dismissible(
            key: Key(product.id.toString()), 
            direction: DismissDirection.endToStart,
            onDismissed: (direction) {
              _favoriteService.remove(product);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.name} removed from favorites')),
              );
            },
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: ListTile(
              leading: Image.asset(product.assetName,  width: 50, fit: BoxFit.cover),
              title: Text(product.name),
              subtitle: const Text('Seoul, South Korea'),
              onTap: () {
                 Navigator.pushNamed(context, '/detail', arguments: product);
              },
            ),
          );
        },
      ),
    );
  }
}