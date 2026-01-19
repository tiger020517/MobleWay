import 'package:flutter/material.dart';

class MyCustomForm extends StatefulWidget {
  const MyCustomForm({super.key});

  @override
  MyCustomFormState createState() {
    return MyCustomFormState();
  }
}

class MyCustomFormState extends State<MyCustomForm> {
  final _formKey = GlobalKey<FormState>();

  final _passWordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passWordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          TextFormField(
            autofocus: true,
            decoration: const InputDecoration(
              filled: true,
              labelText: 'Username',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a username.';
              }
              final hasLetters = RegExp(r'(.*[a-zA-Z]){3,}').hasMatch(value);
              final hasNumbers = RegExp(r'(.*[0-9]){3,}').hasMatch(value);

              if (!hasLetters || !hasNumbers) {
                return 'Username is invalid';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _passWordController,
            obscureText: true,
            decoration: const InputDecoration(
              filled: true,
              labelText: 'Password',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a Password';
              }
              return null;
            }
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              filled: true,
              labelText: 'Confirm Password',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a Confirm Password';
              }
              if (value != _passWordController.text) {
                return 'Confirm Password doesn’t match Password';
              }
              return null;
            }
          ),
          const SizedBox(height: 10),
          TextFormField(
            decoration: const InputDecoration(
              filled: true,
              labelText: 'Email Address',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a Email Address';
              }
              return null;
            }
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              TextButton(
                child: const Text('Sign Up'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.pop(context);
                  }
                },
              ),
            ]
          )
        ]
      ),
    );
  }
}