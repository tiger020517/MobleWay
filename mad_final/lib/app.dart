import 'package:flutter/material.dart';
import 'home.dart';
import 'login.dart';
import 'add_product_page.dart';  
import 'profile_page.dart';  
import 'detail_page.dart';  
import 'modify_product_page.dart';
import 'wishlist_page.dart'; 

class ShrineApp extends StatelessWidget {
  const ShrineApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shrine',
      initialRoute: '/login',
      routes: {
        '/login': (BuildContext context) => const LoginPage(),
        '/': (BuildContext context) => const HomePage(),
        '/add_product': (BuildContext context) => const AddProductPage(),
        '/profile': (BuildContext context) => ProfilePage(),
        '/detail': (BuildContext context) => const DetailPage(),
        '/modify': (BuildContext context) => const ModifyProductPage(),
        '/wishlist': (BuildContext context) => const WishlistPage(),
      },
      theme: ThemeData.light(useMaterial3: true),
    );
  }
}