import 'package:flutter/material.dart';

import 'validation.dart';

void main() => runApp(const MaterialApp(home: ContactForm()));

class ContactForm extends StatefulWidget {
  const ContactForm({super.key});
  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), email = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Contact form')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: validateName,
          ),
          TextFormField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: validateEmail,
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState?.validate() ?? false) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Saved')));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
