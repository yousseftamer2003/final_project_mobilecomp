import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _realtimeDb = FirebaseDatabase.instance.ref();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      log('Auth state changed: ${user?.uid}');
      _user = user;
      if (user != null) {
        _isLoading = true;
        notifyListeners();
        await _loadUserData(user.uid);
        _isLoading = false;
      } else {
        _userModel = null;
        _isLoading = false;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      log('Loading user data for: $uid');
      final snapshot = await _realtimeDb.child('users/$uid').get();
      if (snapshot.exists) {
        _userModel = UserModel.fromMap(snapshot.value as Map);
        log('User data loaded successfully: ${_userModel?.displayName}');
      } else {
        log('No user data found in database for: $uid');
      }
      notifyListeners();
    } catch (e) {
      log('Error loading user data: $e');
      _errorMessage = 'Failed to load user data';
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      await userCredential.user?.updateDisplayName(displayName);

      final userModel = UserModel(
        uid: userCredential.user!.uid,
        email: email,
        displayName: displayName,
        lastSeen: DateTime.now(),
      );

      await _realtimeDb
          .child('users/${userCredential.user!.uid}')
          .set(userModel.toMap());

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(userModel.toMap());

      _userModel = userModel;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'An error occurred during sign up';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      log('Starting sign in for: $email');
      final startTime = DateTime.now();

      await _auth.signInWithEmailAndPassword(email: email, password: password);

      log(
        'Sign in successful, time taken: ${DateTime.now().difference(startTime).inMilliseconds}ms',
      );

      if (_user != null) {
        log('Updating lastSeen for user: ${_user!.uid}');
        await Future.wait([
          _realtimeDb
              .child('users/${_user!.uid}/lastSeen')
              .set(DateTime.now().toIso8601String()),
          _firestore.collection('users').doc(_user!.uid).update({
            'lastSeen': DateTime.now().toIso8601String(),
          }),
        ]);
        log('LastSeen updated successfully');
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      log('Firebase Auth Error: ${e.code} - ${e.message}');
      _errorMessage = e.message ?? 'An error occurred during sign in';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      log('Sign in error: $e');
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      if (_user != null) {
        await _realtimeDb
            .child('users/${_user!.uid}/lastSeen')
            .set(DateTime.now().toIso8601String());

        await _firestore.collection('users').doc(_user!.uid).update({
          'lastSeen': DateTime.now().toIso8601String(),
        });
      }

      await _auth.signOut();
      _userModel = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'An error occurred during sign out';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
