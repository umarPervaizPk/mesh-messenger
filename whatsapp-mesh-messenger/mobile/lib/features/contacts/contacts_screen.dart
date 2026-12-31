import 'package:flutter/material.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: 10,
        itemBuilder: (ctx, i) => ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFF06A79B),
            child: Text('U', style: TextStyle(color: Colors.white)),
          ),
          title: Text('User ${i + 1}'),
          subtitle: const Text('@user$i'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.qr_code),
      ),
    );
  }
}