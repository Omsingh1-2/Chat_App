import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'chat_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Users"),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("users")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          var users = snapshot.data!.docs;
          String currentUserId =
          FirebaseAuth.instance.currentUser!.uid;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              var user = users[index];

              return Padding(
  padding: const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 6,
  ),
  child: Card(
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.all(12),

      leading: CircleAvatar(
        radius: 28,
        child: Text(
          user["name"][0].toUpperCase(),
        ),
      ),

      title: Text(
        user["name"],
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),

      subtitle: Text(user["email"]),

      trailing: const Icon(
        Icons.chat,
      ),

      onTap: () {
         Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChatPage(
        receiverId: user.id,
        receiverName: user["name"],
      ),
    ),
  );
      },
    ),
  ),
);
            },
          );
        },
      ),
    );
  }
}