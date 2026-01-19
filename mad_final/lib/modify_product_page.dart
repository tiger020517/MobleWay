import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ModifyProductPage extends StatefulWidget {
  const ModifyProductPage({Key? key}) : super(key: key);

  @override
  _ModifyProductPageState createState() => _ModifyProductPageState();
}

class _ModifyProductPageState extends State<ModifyProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _imageFile;
  String? _existingImageURL;
  bool _isLoading = false;
  String _docId = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String? docId =
        ModalRoute.of(context)?.settings.arguments as String?;
    if (docId != null) {
      _docId = docId;
      _loadProductData(docId);
    }
  }

  Future<void> _loadProductData(String docId) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('products')
          .doc(docId)
          .get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _nameController.text = data['name'];
        _priceController.text = data['price'].toString();
        _descriptionController.text = data['description'];
        setState(() {
          _existingImageURL = data['imageURL'];
        });
      }
    } catch (e) {
      //
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProduct() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String imageURL = _existingImageURL ?? '';  

      if (_imageFile != null) {
        String fileName = 'products/${DateTime.now().millisecondsSinceEpoch}.png';
        Reference storageRef =
            FirebaseStorage.instance.ref().child(fileName);
        await storageRef.putFile(_imageFile!);
        imageURL = await storageRef.getDownloadURL();
      }

      await FirebaseFirestore.instance
          .collection('products')
          .doc(_docId)
          .update({
        'name': _nameController.text,
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'description': _descriptionController.text,
        'imageURL': imageURL,
        'updated': FieldValue.serverTimestamp(),  
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product updated successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update product: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modify Product'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveProduct,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  InkWell(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                      ),
                      alignment: Alignment.center,
                      child: _imageFile != null
                          ? Image.file(_imageFile!, fit: BoxFit.cover)
                          : (_existingImageURL != null
                              ? Image.network(_existingImageURL!,
                                  fit: BoxFit.cover)
                              : const Text('Tap to select image')),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Product Name'),
                  ),
                  const SizedBox(height: 12.0),
                  TextField(
                    controller: _priceController,
                    decoration: const InputDecoration(labelText: 'Product Price'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12.0),
                  TextField(
                    controller: _descriptionController,
                    decoration:
                        const InputDecoration(labelText: 'Product Description'),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
    );
  }
}