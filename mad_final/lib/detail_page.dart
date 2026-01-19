import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'wishlist_provider.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({Key? key}) : super(key: key);

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) {
      return 'N/A';
    }
    return DateFormat.yMd().add_Hms().format(timestamp.toDate());
  }

  void _handleLike(DocumentReference docRef, String? myUID, List<dynamic> likedBy,
      BuildContext context) {
    if (myUID == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please log in to like')));
      return;
    }

    if (likedBy.contains(myUID)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You have already liked this item.')));
    } else {
      docRef.update({
        'likes': FieldValue.increment(1),
        'likedBy': FieldValue.arrayUnion([myUID]),
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Liked!')));
    }
  }

  void _handleDelete(
      DocumentReference docRef, BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: const Text('Are you sure you want to delete this item?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () async {
                try {
                  await docRef.delete();
                  Navigator.of(dialogContext).pop(); 
                  Navigator.of(context).pop();
                } catch (e) {
                  //...
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? docId =
        ModalRoute.of(context)?.settings.arguments as String?;
    final String? myUID = FirebaseAuth.instance.currentUser?.uid;
    final DocumentReference docRef =
        FirebaseFirestore.instance.collection('products').doc(docId);
    
    final wishlistProvider =
        Provider.of<WishlistProvider>(context, listen: false);
      

    return StreamBuilder<DocumentSnapshot>(
      stream: docRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Product not found.')),
          );
        }

        Map<String, dynamic> data =
            snapshot.data!.data() as Map<String, dynamic>;
        String productUID = data['uid'] ?? '';
        bool isOwner = (productUID == myUID);  

        return Scaffold(
          appBar: AppBar(
            title: Text(data['name'] ?? 'Detail'),
            actions: [
              if (isOwner)
                IconButton(
                  icon: const Icon(Icons.create),  
                  onPressed: () {
                    Navigator.pushNamed(context, '/modify', arguments: docId);
                  },
                ),
              if (isOwner)
                IconButton(
                  icon: const Icon(Icons.delete),  
                  onPressed: () {
                    _handleDelete(docRef, context);
                  },
                ),
            ],
          ),
          floatingActionButton: Consumer<WishlistProvider>(
            builder: (context, wishlist, child) {
               
              final bool isInWishlist = wishlist.isAdded(docId!);

              return FloatingActionButton(
                onPressed: () {
                   
                   
                  wishlistProvider.toggleWishlist(docId);
                },
                 
                child: Icon(
                  isInWishlist ? Icons.check : Icons.shopping_cart,
                ),
              );
            },
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Hero(
                  tag: docId!,  
                  child: Image.network(
                    data['imageURL'] ?? '',
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(height: 250, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 16.0),

                Text(
                  data['name'] ?? 'No Name',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8.0),

                Text(
                  NumberFormat.simpleCurrency(
                          locale: Localizations.localeOf(context).toString())
                      .format(data['price'] ?? 0.0),
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: Colors.redAccent),
                ),
                const SizedBox(height: 16.0),

                Text(
                  data['description'] ?? 'No Description',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16.0),
                const Divider(),
                
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.thumb_up,
                         
                        color: (data['likedBy'] as List<dynamic>)
                                .contains(myUID)
                            ? Colors.blue
                            : Colors.grey,
                      ),
                      onPressed: () {
                        _handleLike(
                            docRef, myUID, data['likedBy'] as List<dynamic>, context);
                      },
                    ),
                    Text(
                      (data['likes'] ?? 0).toString(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const Divider(),

                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Author UID'),
                  subtitle: Text(productUID),
                ),
                ListTile(
                  leading: const Icon(Icons.av_timer),
                  title: const Text('Creation Time'),
                  subtitle: Text(_formatTimestamp(data['created'] as Timestamp?)),
                ),
                ListTile(
                  leading: const Icon(Icons.update),
                  title: const Text('Recent Update Time'),
                  subtitle: Text(_formatTimestamp(data['updated'] as Timestamp?)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}