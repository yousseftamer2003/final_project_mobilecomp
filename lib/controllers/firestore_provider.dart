import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FirestoreProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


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
}

