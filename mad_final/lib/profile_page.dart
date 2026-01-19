import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'profile_provider.dart';
import 'wishlist_provider.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({Key? key}) : super(key: key);

  final User? _user = FirebaseAuth.instance.currentUser;
  final String _defaultImageURL =
      'http://handong.edu/site/handong/res/img/logo.png';

  Future<void> _signOut(BuildContext context) async {
    try {
      Provider.of<WishlistProvider>(context, listen: false).clearWishlist();
      await GoogleSignIn.instance.signOut();
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, '/login', (Route<dynamic> route) => false);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to sign out: $e')),
      );
    }
  }

  Future<void> _saveChanges(
      ProfileProvider provider, String uid) async {
    if (uid.isEmpty) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'status_message': provider.statusController.text,
      });
      provider.saveEditing();
    } catch (e) {
      print("Error saving status: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('Not logged in')),
      );
    }

    final profileProvider = Provider.of<ProfileProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(profileProvider.isEditing
                ? Icons.save  
                : Icons.edit  
                ),
            tooltip: profileProvider.isEditing ? 'Save' : 'Edit',
            onPressed: () {
              if (profileProvider.isEditing) {
                _saveChanges(profileProvider, _user!.uid);
              } else {
                DocumentReference userDoc = FirebaseFirestore.instance
                    .collection('users')
                    .doc(_user!.uid);
                userDoc.get().then((snapshot) {
                  if (snapshot.exists) {
                    var data = snapshot.data() as Map<String, dynamic>;
                    profileProvider.startEditing(
                        data['status_message'] ?? '...');
                  }
                });
              }
            },
          ),
          if (profileProvider.isEditing)
            IconButton(
              icon: const Icon(Icons.cancel),
              tooltip: 'Cancel',
              onPressed: () {
                profileProvider.cancelEditing();
              },
            ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: 'Logout',
            onPressed: () {
              _signOut(context);
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(_user!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('User data not found.'));
          }

          Map<String, dynamic> data =
              snapshot.data!.data() as Map<String, dynamic>;

          String photoURL = _user!.isAnonymous
              ? _defaultImageURL
              : (_user!.photoURL ?? _defaultImageURL);
          String name = data['name'] ?? 'Anonymous';  
          String email = data['email'] ?? 'N/A';  
          String uid = data['uid'] ?? 'No UID';
          String statusMessage = data['status_message'] ?? '';

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: <Widget>[
                Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(photoURL),
                    backgroundColor: Colors.grey.shade300,
                  ),
                ),
                const SizedBox(height: 24.0),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.shield),
                    title: const Text('UID'),
                    subtitle: Text(uid),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Name'),
                    subtitle: Text(name),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.email),
                    title: const Text('Email'),
                    subtitle: Text(email),
                  ),
                ),
                const SizedBox(height: 16.0),
                
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.message),
                    title: const Text('Status Message'),
                    subtitle: profileProvider.isEditing
                        ? TextField(
                            controller: profileProvider.statusController,
                            autofocus: true,
                            decoration: const InputDecoration(
                              hintText: 'Enter your status...',
                            ),
                          )
                        : Text(statusMessage), 
                  ),
                ),
                const SizedBox(height: 32.0),
                const Divider(),
                Text(
                  name,  
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}