import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'package:provider/provider.dart';
import 'wishlist_provider.dart'; 
import 'profile_provider.dart'; 
import 'login_provider.dart'; 
import 'dropdown_provider.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => WishlistProvider()),
        ChangeNotifierProvider(create: (context) => ProfileProvider()),
        ChangeNotifierProvider(create: (context) => LoginProvider()), // 
        ChangeNotifierProvider(create: (context) => DropDownProvider()), //
      ],
      child: const ShrineApp(),
    ),
  );
}
