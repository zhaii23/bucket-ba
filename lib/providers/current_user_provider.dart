import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CurrentUserProvider extends ChangeNotifier {
  String? uid;
  Map<String, dynamic> data = {};
  bool isLoading = true;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CurrentUserProvider() {
    _init();
  }

  Future<void> _init() async {
    User? user = _auth.currentUser;
    if (user != null) {
      await loadUser(user.uid);
    } else {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUser(String userId) async {
    isLoading = true;
    notifyListeners();

    uid = userId;

    try {
      DocumentSnapshot doc =
      await _firestore.collection('users').doc(uid).get();
      data = doc.data() as Map<String, dynamic>? ?? {};
    } catch (e) {
      debugPrint("Error loading user: $e");
      data = {};
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    if (uid != null) {
      await loadUser(uid!);
    }
  }

  // Removed set2FA method

  // Helper getters
  String get username => data['username'] ?? "User";
  String get name => data['name'] ?? "";
  String get email => data['email'] ?? "";
  String get profilePic => data['profilePic'] ?? "";
  String get coverPhoto => data['coverPhoto'] ?? "";
  String get bio => data['bio'] ?? "";
  int get followersCount => data['followersCount'] ?? 0;
  int get followingCount => data['followingCount'] ?? 0;

  // Removed is2FAEnabled getter

  Future<void> updateProfile(Map<String, dynamic> updatedFields) async {
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).update(updatedFields);
    await refreshUser();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    uid = null;
    data = {};
    isLoading = true;
    notifyListeners();
  }
}