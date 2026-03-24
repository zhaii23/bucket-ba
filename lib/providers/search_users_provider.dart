import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchUsersProvider extends ChangeNotifier {
  bool isLoading = false;
  String searchText = '';

  List<QueryDocumentSnapshot<Map<String, dynamic>>> allUsers = [];
  List<QueryDocumentSnapshot<Map<String, dynamic>>> results = [];

  final Set<String> processingFollows = {};

  Future<void> loadUsers(String? currentUid) async {
    isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .get();

      allUsers = snapshot.docs.where((doc) => doc.id != currentUid).toList();
    } catch (e) {
      debugPrint('Load users error: $e');
      allUsers = [];
      results = [];
    }

    isLoading = false;
    notifyListeners();
  }

  void searchUsers(String value) {
    final query = value.trim().toLowerCase();
    searchText = value;

    if (query.isEmpty) {
      results = [];
      notifyListeners();
      return;
    }

    final filtered = allUsers.where((doc) {
      final data = doc.data();

      final name = (data['name'] ?? '').toString().toLowerCase();
      final username = (data['username'] ?? '').toString().toLowerCase();

      return name.contains(query) || username.contains(query);
    }).toList();

    filtered.sort((a, b) {
      final aData = a.data();
      final bData = b.data();

      final aName = (aData['name'] ?? '').toString().toLowerCase();
      final bName = (bData['name'] ?? '').toString().toLowerCase();

      final aUsername = (aData['username'] ?? '').toString().toLowerCase();
      final bUsername = (bData['username'] ?? '').toString().toLowerCase();

      final aStarts = aName.startsWith(query) || aUsername.startsWith(query);
      final bStarts = bName.startsWith(query) || bUsername.startsWith(query);

      if (aStarts && !bStarts) return -1;
      if (!aStarts && bStarts) return 1;

      return aUsername.compareTo(bUsername);
    });

    results = filtered;
    notifyListeners();
  }

  Future<void> toggleFollow({
    required String currentUid,
    required String targetUid,
    required Future<void> Function() refreshCurrentUser,
  }) async {
    if (currentUid == targetUid) return;
    if (processingFollows.contains(targetUid)) return;

    processingFollows.add(targetUid);
    notifyListeners();

    try {
      final firestore = FirebaseFirestore.instance;

      final currentUserRef = firestore.collection('users').doc(currentUid);
      final targetUserRef = firestore.collection('users').doc(targetUid);

      final followerRef = targetUserRef.collection('followers').doc(currentUid);
      final followingRef =
      currentUserRef.collection('following').doc(targetUid);

      final followerDoc = await followerRef.get();
      final isFollowing = followerDoc.exists;

      final batch = firestore.batch();

      if (isFollowing) {
        batch.delete(followerRef);
        batch.delete(followingRef);

        batch.update(targetUserRef, {
          'followersCount': FieldValue.increment(-1),
        });

        batch.update(currentUserRef, {
          'followingCount': FieldValue.increment(-1),
        });
      } else {
        batch.set(followerRef, {
          'uid': currentUid,
          'timestamp': FieldValue.serverTimestamp(),
        });

        batch.set(followingRef, {
          'uid': targetUid,
          'timestamp': FieldValue.serverTimestamp(),
        });

        batch.update(targetUserRef, {
          'followersCount': FieldValue.increment(1),
        });

        batch.update(currentUserRef, {
          'followingCount': FieldValue.increment(1),
        });
      }

      await batch.commit();

      await loadUsers(currentUid);

      if (searchText.trim().isNotEmpty) {
        searchUsers(searchText);
      }

      await refreshCurrentUser();
    } catch (e) {
      debugPrint('Toggle follow error: $e');
    } finally {
      processingFollows.remove(targetUid);
      notifyListeners();
    }
  }

  bool isProcessing(String uid) => processingFollows.contains(uid);
}