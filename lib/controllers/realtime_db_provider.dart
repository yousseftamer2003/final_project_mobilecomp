import 'dart:developer';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../models/conversation_model.dart';

class RealtimeDbProvider extends ChangeNotifier {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  List<ConversationModel> _conversations = [];
  List<MessageModel> _chatMessages = [];
  bool _isLoading = false;

  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get chatMessages => _chatMessages;
  bool get isLoading => _isLoading;

  void listenToConversations(String userId) {
    log('Starting to listen to conversations for user: $userId');
    
    _database.child('conversations').onValue.listen((event) {
      final loadStartTime = DateTime.now();
      log('Conversations data received');
      
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        log('Processing ${data.length} total conversations');
        
        _conversations = data.entries
            .map((entry) {
              final convData = entry.value as Map<dynamic, dynamic>;
              final participants = List<String>.from(
                convData['participants'] ?? [],
              );

              if (participants.contains(userId)) {
                return ConversationModel.fromMap(entry.key, convData);
              }
              return null;
            })
            .whereType<ConversationModel>()
            .toList()
          ..sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
        
        log('Found ${_conversations.length} conversations for user, processing took: ${DateTime.now().difference(loadStartTime).inMilliseconds}ms');
        notifyListeners();
      } else {
        log('No conversations found');
        _conversations = [];
        notifyListeners();
      }
    });
  }

  void listenToChatMessages(String conversationId) {
    log('Starting to listen to messages in conversation: $conversationId');
    
    _database.child('chats/$conversationId/messages').onValue.listen((event) {
      final loadStartTime = DateTime.now();
      
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        log('Loading ${data.length} messages');
        
        _chatMessages = data.entries
            .map((entry) => MessageModel.fromMap(entry.key, entry.value as Map))
            .toList();

        _chatMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        
        log('Messages loaded and sorted, took: ${DateTime.now().difference(loadStartTime).inMilliseconds}ms');
        notifyListeners();
      } else {
        log('No messages found in conversation');
        _chatMessages = [];
        notifyListeners();
      }
    });
  }

  Future<String> getOrCreateConversation(String userId1, String userId2) async {
    try {
      final participants = [userId1, userId2]..sort();
      final conversationId = '${participants[0]}_${participants[1]}';

      final snapshot = await _database.child('conversations/$conversationId').get();

      if (!snapshot.exists) {
        await _database.child('conversations/$conversationId').set({
          'id': conversationId,
          'participants': participants,
          'lastMessage': '',
          'lastMessageTime': DateTime.now().millisecondsSinceEpoch,
          'lastMessageSenderId': '',
          'unreadCount': {userId1: 0, userId2: 0},
        });
      }

      return conversationId;
    } catch (e) {
      log('Error getting/creating conversation: $e');
      rethrow;
    }
  }

  Future<void> sendMessageToConversation({
    required String conversationId,
    required String senderId,
    required String senderName,
    required String text,
    required String receiverId,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final messageRef = _database.child('chats/$conversationId/messages').push();
      final message = MessageModel(
        id: messageRef.key!,
        senderId: senderId,
        senderName: senderName,
        text: text,
        timestamp: DateTime.now(),
        receiverId: receiverId,
      );

      await messageRef.set(message.toMap());

      await _database.child('conversations/$conversationId').update({
        'lastMessage': text,
        'lastMessageTime': message.timestamp.millisecondsSinceEpoch,
        'lastMessageSenderId': senderId,
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      log('Error sending message: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      log('Fetching user data for: $userId');
      final startTime = DateTime.now();
      
      final snapshot = await _database.child('users/$userId').get();
      
      log('User data fetch took: ${DateTime.now().difference(startTime).inMilliseconds}ms');
      
      if (snapshot.exists) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }
      log('No data found for user: $userId');
      return null;
    } catch (e) {
      log('Error getting user data: $e');
      return null;
    }
  }

  void clearChatMessages() {
    _chatMessages = [];
    notifyListeners();
  }
}
