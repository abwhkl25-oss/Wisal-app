
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class ChatService {
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseStorage storage =
      FirebaseStorage.instance;

  final Uuid uuid = const Uuid();

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    await firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
      'senderId': senderId,
      'text': text,
      'type': 'text',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> uploadFile({
    required String chatId,
    required String senderId,
    required File file,
  }) async {
    final id = uuid.v4();

    final ref = storage.ref(
      'chats/$chatId/$senderId/$id',
    );

    await ref.putFile(file);

    return await ref.getDownloadURL();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> messages(
    String chatId,
  ) {
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots();
  }
}
