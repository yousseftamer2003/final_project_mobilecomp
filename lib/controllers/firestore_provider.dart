import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/message_model.dart';

class FirestoreProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<MessageModel> _firestoreMessages = [];
  bool _isLoading = false;

  List<MessageModel> get firestoreMessages => _firestoreMessages;
  bool get isLoading => _isLoading;

  void listenToFirestoreMessages() {
    _firestore
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .listen((snapshot) {
      _firestoreMessages =
          snapshot.docs.map((doc) => MessageModel.fromMap(doc.id, doc.data())).toList();
      notifyListeners();
    });
  }

  Future<void> sendMessage({
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final docRef = _firestore.collection('messages').doc();
      final message = MessageModel(
        id: docRef.id,
        senderId: senderId,
        senderName: senderName,
        text: text,
        timestamp: DateTime.now(),
      );

      await docRef.set(message.toMap());

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      log('Error sending message to Firestore: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteMessage(String messageId) async {
    try {
      await _firestore.collection('messages').doc(messageId).delete();
    } catch (e) {
      log('Error deleting message: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs
          .map(
            (doc) => {
              'uid': doc.id,
              'displayName': doc.data()['displayName'] ?? 'Unknown',
              'email': doc.data()['email'] ?? '',
            },
          )
          .toList();
    } catch (e) {
      log('Error getting users: $e');
      return [];
    }
  }

  Future<Map<String, int>> getChatStatistics() async {
    try {
      final messagesSnapshot = await _firestore.collection('messages').get();
      final usersSnapshot = await _firestore.collection('users').get();

      return {
        'totalMessages': messagesSnapshot.docs.length,
        'totalUsers': usersSnapshot.docs.length,
      };
    } catch (e) {
      log('Error getting statistics: $e');
      return {'totalMessages': 0, 'totalUsers': 0};
    }
  }
}

