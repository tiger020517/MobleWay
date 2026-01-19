import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: null,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        await _createUserData(userCredential.user!);
      }

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google 로그인 실패: $e')),
        );
      }
    }
  }
  Future<void> _signInAnonymously(BuildContext context) async {
    try {
      final UserCredential userCredential =
          await _auth.signInAnonymously();

      if (userCredential.user != null) {
        await _createUserData(userCredential.user!);
      }

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('게스트 로그인 실패: $e')),
        );
      }
    }
  }

  Future<void> _createUserData(User user) async {
    DocumentReference userDoc =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

    final docSnapshot = await userDoc.get();
    if (docSnapshot.exists) {
      return;
    }

    String statusMessage = "I promise to take the test honestly before GOD.";
    Map<String, dynamic> dataToSave;

    if (user.isAnonymous) {
      dataToSave = {
        'uid': user.uid,
        'status_message': statusMessage,
      };
    } else {
      dataToSave = {
        'name': user.displayName,
        'email': user.email,
        'uid': user.uid,
        'status_message': statusMessage,
      };
    }

    try {
      await userDoc.set(dataToSave);
    } catch (e) {
      print('Firestore \'users\' 문서 생성 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          children: <Widget>[
            const SizedBox(height: 80.0),
            Column(
              children: <Widget>[
                Image.asset('assets/diamond.png'),
                const SizedBox(height: 16.0),
                const Text('SHRINE'),
              ],
            ),
            const SizedBox(height: 120.0),
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text('Sign in with Google'),
              onPressed: () {
                _signInWithGoogle(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: Colors.white,
                foregroundColor: Colors.black54,
              ),
            ),
            const SizedBox(height: 12.0),
            TextButton(
              child: const Text('Continue as Guest'),
              onPressed: () {
                _signInAnonymously(context);
              },
              style: TextButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}