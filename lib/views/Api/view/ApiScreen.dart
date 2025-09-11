import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Apiscreen extends StatefulWidget {
  const Apiscreen({super.key});

  @override
  State<Apiscreen> createState() => _ApiscreenState();
}

class _ApiscreenState extends State<Apiscreen> {
  List<dynamic> users = [];

  void fetchUsers() async {
    const url = 'https://randomuser.me/api/?results=10';
    final uri = Uri.parse(url);
    final response = await http.get(uri);
    final json = jsonDecode(response.body);
    setState(() {
      users = json['results'];
    });
    print("Completed ✅");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API CALLED')),
      body: users.isEmpty
          ? const Center(child: Text("Press the button to fetch users"))
          : ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          final firstName = user['name']['first'];
          final lastName = user['name']['last'];
          final email = user['email'];
          final picture = user['picture']['thumbnail'];

          return ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(picture),
            ),
            title: Text("$firstName $lastName"),
            subtitle: Text(email),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: fetchUsers,
        child: const Icon(Icons.download),
      ),
    );
  }
}
