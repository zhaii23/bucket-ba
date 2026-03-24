import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PostCommentsProvider extends ChangeNotifier {
  final String postId;

  PostCommentsProvider({required this.postId});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController commentController = TextEditingController();

  String get currentUid => _auth.currentUser!.uid;

  Stream<DocumentSnapshot> getPost() {
    return _firestore.collection('posts').doc(postId).snapshots();
  }

  Stream<QuerySnapshot> getMainComments() {
    return _firestore
        .collection('comments')
        .where('postId', isEqualTo: postId)
        .where('parentCommentId', isNull: true)
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  Stream<QuerySnapshot> getReplies(String parentCommentId) {
    return _firestore
        .collection('comments')
        .where('postId', isEqualTo: postId)
        .where('parentCommentId', isEqualTo: parentCommentId)
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  Stream<DocumentSnapshot> getUser(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  Future<void> togglePostLike(String targetPostId, List likes) async {
    if (likes.contains(currentUid)) {
      await _firestore.collection('posts').doc(targetPostId).update({
        'likes': FieldValue.arrayRemove([currentUid]),
      });
    } else {
      await _firestore.collection('posts').doc(targetPostId).update({
        'likes': FieldValue.arrayUnion([currentUid]),
      });
    }
  }

  Future<void> toggleCommentLike(String commentId, List likes) async {
    if (likes.contains(currentUid)) {
      await _firestore.collection('comments').doc(commentId).update({
        'likes': FieldValue.arrayRemove([currentUid]),
      });
    } else {
      await _firestore.collection('comments').doc(commentId).update({
        'likes': FieldValue.arrayUnion([currentUid]),
      });
    }
  }

  Future<void> addComment() async {
    final text = commentController.text.trim();
    if (text.isEmpty) return;

    await _firestore.collection('comments').add({
      'postId': postId,
      'parentCommentId': null,
      'uid': currentUid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'likes': [],
    });

    commentController.clear();
    notifyListeners();
  }

  Future<void> addReply(String parentCommentId, String text) async {
    final replyText = text.trim();
    if (replyText.isEmpty) return;

    await _firestore.collection('comments').add({
      'postId': postId,
      'parentCommentId': parentCommentId,
      'uid': currentUid,
      'text': replyText,
      'timestamp': FieldValue.serverTimestamp(),
      'likes': [],
    });
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }
}