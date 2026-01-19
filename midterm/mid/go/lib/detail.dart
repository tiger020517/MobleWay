import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'model/product.dart';
import 'favorite.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final FavoriteService _favoriteService = FavoriteService();

  @override
  Widget build(BuildContext context) {
    final Product product = ModalRoute.of(context)!.settings.arguments as Product;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
      ),
      body: ListView(
        children: <Widget>[
          Stack(
            children: <Widget>[
              Hero(
                tag: 'hero-product-${product.id}',
                child: InkWell(
                  onDoubleTap: (){
                    setState(() {
                      if (_favoriteService.isFavorite(product)) {_favoriteService.remove(product);}
                      else {_favoriteService.add(product);}
                    });
                  },
                  child: Image.asset(
                    product.assetName,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 300,
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  icon: Icon(
                    _favoriteService.isFavorite(product) ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                    size: 30,
                  ),
                  onPressed: () {
                    setState(() {
                      if (_favoriteService.isFavorite(product)) {
                        _favoriteService.remove(product);
                      } else {
                        _favoriteService.add(product);
                      }
                    });
                  },
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 250.0,
                  child: AnimatedTextKit(
                    animatedTexts: [
                      TypewriterAnimatedText(
                        product.name,
                        textStyle: Theme.of(context).textTheme.headlineSmall,
                        speed: const Duration(milliseconds: 100),
                      ),
                    ],
                    totalRepeatCount: 4,
                    pause: const Duration(milliseconds: 1000),
                    displayFullTextOnTap: true,
                    stopPauseOnTap: true,
                  ),
                ),
                const SizedBox(height: 8.0),
                const Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber),
                    Icon(Icons.star, color: Colors.amber),
                    Icon(Icons.star, color: Colors.amber),
                    Icon(Icons.star, color: Colors.amber),
                    Icon(Icons.star_border, color: Colors.amber),
                  ],
                ),
                const SizedBox(height: 16.0),
                const ListTile(
                  leading: Icon(Icons.location_on),
                  title: Text('Seoul, South Korea'),
                ),
                const ListTile(
                  leading: Icon(Icons.phone),
                  title: Text('(+82) 02-1234-5678'),
                ),
                const Divider(),
                const SizedBox(height: 16.0),
                const Text(
                  'Description',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8.0),
                const Text(
                  'A luxurious hotel located in the heart of the city, offering stunning views and world-class amenities. Perfect for both business and leisure travelers.',
                  style: TextStyle(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}