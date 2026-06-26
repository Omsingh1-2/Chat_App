import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ChatPage({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  TextEditingController messageController =
      TextEditingController();

  String getChatRoomId(
      String user1, String user2) {
    List<String> ids = [user1, user2];
    ids.sort();
    return ids.join("_");
  }

  sendMessage() async {
    String currentUser =
        FirebaseAuth.instance.currentUser!.uid;

    String roomId = getChatRoomId(
      currentUser,
      widget.receiverId,
    );

    await FirebaseFirestore.instance
        .collection("chatrooms")
        .doc(roomId)
        .collection("messages")
        .add({
      "senderId": currentUser,
      "message": messageController.text,
      "timestamp": Timestamp.now(),
    });

    messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    String currentUser =
        FirebaseAuth.instance.currentUser!.uid;

    String roomId = getChatRoomId(
      currentUser,
      widget.receiverId,
    );

    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
     appBar: AppBar(
  elevation: 0,
  backgroundColor: Colors.blue,
  title: Row(
    children: [
      CircleAvatar(
        radius: 20,
        backgroundColor: Colors.white,
        child: Text(
          widget.receiverName[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.receiverName,
            style: const TextStyle(fontSize: 18),
          ),
          const Text(
            "Online",
            style: TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    ],
  ),
),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection("chatrooms")
                  .doc(roomId)
                  .collection("messages")
                  .orderBy("timestamp")
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox();
                }

                var messages =
                    snapshot.data!.docs;

                return ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    var msg = messages[index];

                    bool isMe =
                        msg["senderId"] ==
                            currentUser;

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
  constraints: BoxConstraints(
    maxWidth: MediaQuery.of(context).size.width * 0.75,
  ),
  margin: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 5,
  ),
  padding: const EdgeInsets.symmetric(
    horizontal: 15,
    vertical: 12,
  ),
  decoration: BoxDecoration(
    color: isMe
        ? Colors.blue
        : Colors.grey.shade300,
    borderRadius: BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomLeft:
          Radius.circular(isMe ? 20 : 0),
      bottomRight:
          Radius.circular(isMe ? 0 : 20),
    ),
  ),
  child: Text(
    msg["message"],
    style: TextStyle(
      color:
          isMe ? Colors.white : Colors.black87,
      fontSize: 15,
    ),
  ),
),
                    );
                  },
                );
              },
            ),
          ),
          Container(
  padding: const EdgeInsets.all(12),
  decoration: const BoxDecoration(
    color: Colors.white,
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 8,
      ),
    ],
  ),
  child: Row(
    children: [
      Expanded(
        child: TextField(
          controller: messageController,
          decoration: InputDecoration(
            hintText: "Type a message...",
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
          ),
        ),
      ),

      const SizedBox(width: 10),

      CircleAvatar(
        radius: 25,
        backgroundColor: Colors.blue,
        child: IconButton(
          onPressed: sendMessage,
          icon: const Icon(
            Icons.send,
            color: Colors.white,
          ),
        ),
      ),
    ],
  ),
),
        ],
      ),
    );
  }
}