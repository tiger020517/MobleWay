import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'wishlist_provider.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final Set<String> productIDs = wishlistProvider.productIDs;

    final NumberFormat formatter = NumberFormat.simpleCurrency(
        locale: Localizations.localeOf(context).toString());

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
      ),
      body: productIDs.isEmpty
          ? const Center(
              child: Text('Your wishlist is empty.'),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where(FieldPath.documentId, whereIn: productIDs.toList())
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No items found.'));
                }

                var docs = snapshot.data!.docs;
 
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var doc = docs[index];
                    var data = doc.data() as Map<String, dynamic>;

                    return ListTile(
                      leading: Image.network(
                        data['imageURL'] ?? '',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                      title: Text(data['name'] ?? 'No Name'),
                      subtitle: Text(formatter.format(data['price'] ?? 0.0)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),  
                        onPressed: () {
                          wishlistProvider.toggleWishlist(doc.id);
                        },
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, '/detail',
                            arguments: doc.id);
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}