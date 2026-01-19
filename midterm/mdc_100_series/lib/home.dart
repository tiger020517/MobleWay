// Copyright 2018-present the Flutter authors. All Rights Reserved.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'model/product.dart';
import 'model/products_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isGridView = true;

  final List<bool> _selection = [true, false];
  List<Card> _buildCards(BuildContext context) {
    List<Product> products = ProductsRepository.loadProducts(Category.all);

    if (products.isEmpty) {
      return const <Card>[];
    }

    final ThemeData theme = Theme.of(context);
    final NumberFormat formatter = NumberFormat.simpleCurrency(
        locale: Localizations.localeOf(context).toString());

    return products.map((product) {
      return Card(
        clipBehavior: Clip.antiAlias,
        // TODO: Adjust card heights (103)
        child: isGridView ? buildGridCard(context, product) : buildListCard(context, product),
      );
    }).toList();
  }
  Widget buildGridCard(BuildContext context, Product product)
  {
    final ThemeData theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AspectRatio(
          aspectRatio: 18 / 11,
          child: Hero(
            tag: 'hero-product-${product.id}',
            child: Image.asset(
              product.assetName,
              fit: BoxFit.fitWidth
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row( 
                children: List.generate(product.stars, (index) {
                    return const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 16.0,
                    );
                  }),
                ),
                const SizedBox(height: 4.0),
                Text(
                  product.name,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                ),
                const SizedBox(height: 4.0),
                const Text('Seoul, Korea'),
                const Spacer(),
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/detail', arguments: product, );
                    },
                    child: const Text('more'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ]
    );
  }

  Widget buildListCard(BuildContext context, Product product) {
  final ThemeData theme = Theme.of(context);
  
  return SizedBox(
    height: 120,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 120,
          child: Hero(
            tag: 'hero-product-${product.id}',
            child: Image.asset(
              product.assetName,
              fit: BoxFit.fitWidth
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Row(
                  children: [ Icon(Icons.star), Icon(Icons.star), Icon(Icons.star) ],
                ),
                const SizedBox(height: 4.0),
                Text(
                  product.name,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                ),
                const SizedBox(height: 4.0),
                const Text('Seoul, Korea'),
                const Spacer(),
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/detail', arguments: product, );
                    },
                    child: const Text('more'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
/*crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 18 / 11,
              child: Image.asset(
                product.assetName,
                package: product.assetPackage,
                fit: BoxFit.fitWidth,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
                child: Column(
                  // TODO: Align labels to the bottom and center (103)
                  crossAxisAlignment: CrossAxisAlignment.start,
                  // TODO: Change innermost Column (103)
                  children: <Widget>[
                    // TODO: Handle overflowing labels (103)
                    Text(
                      product.name,
                      style: theme.textTheme.titleLarge,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      formatter.format(product.price),
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
          ],*/
  Widget buildGridView(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation){
        return GridView.count(
          crossAxisCount: orientation == Orientation.portrait ? 2 : 3,
          padding: const EdgeInsets.all(16.0),
          childAspectRatio: 0.74,
          children: _buildCards(context),
        );
      },
    );
  }
  Widget buildListView(BuildContext context) {
    List<Card> cards = _buildCards(context);
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: cards.map((card) {
        return SizedBox(
          height: 250.0,
          child: card,
        );
      }).toList(),
    );
  }
  // TODO: Add a variable for Category (104)
  @override
  Widget build(BuildContext context) {
    // TODO: Return an AsymmetricView (104)
    // TODO: Pass Category variable to AsymmetricView (104)
    return Scaffold(
      appBar: AppBar(
        title: const Text('SHRINE'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(
              Icons.search,
              semanticLabel: 'search',
            ),
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.language,
              semanticLabel: 'filter',
            ),
            onPressed: () async { 
              final Uri url = Uri.parse('https://www.handong.edu/');
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align (
              alignment: Alignment.centerRight,
              child:ToggleButtons(
              isSelected: _selection,
              onPressed: (int index) {
                setState(() {
                  isGridView = (index == 0);
                  for (int i = 0; i < _selection.length; i++) {
                    _selection[i] = (i == index);
                  }
                });
              },
              children: const <Widget>[
                Icon(Icons.grid_view),
                Icon(Icons.view_list),
              ],
            ),
            )
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color:  Colors.blue,
              ),
              child: Text(
                'Shrine Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pushNamed(context, '/');
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Search'),
              onTap: () {
                Navigator.pushNamed(context, '/search');
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_city),
              title: const Text('Favorite Hotels'),
              onTap: () {
                Navigator.pushNamed(context, '/favorite_hotels');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('My page'),
              onTap: () {
                Navigator.pushNamed(context, '/my_page');
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pushNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: isGridView ? buildGridView(context) : buildListView(context),
      resizeToAvoidBottomInset: false,
    );
  }
}