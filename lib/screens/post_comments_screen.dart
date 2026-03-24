import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../providers/post_comments_provider.dart';
import '../widgets/comment_tile.dart';

class PostCommentsScreen extends StatelessWidget {
  final String postId;

  const PostCommentsScreen({
    super.key,
    required this.postId,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PostCommentsProvider(postId: postId),
      child: const _PostCommentsView(),
    );
  }
}

class _PostCommentsView extends StatelessWidget {
  const _PostCommentsView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PostCommentsProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1F22),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1F22),
        title: const Text("Post"),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<DocumentSnapshot>(
              stream: provider.getPost(),
              builder: (context, postSnapshot) {
                if (!postSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!postSnapshot.data!.exists) {
                  return const Center(
                    child: Text(
                      "Post not found",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final postData =
                postSnapshot.data!.data() as Map<String, dynamic>;

                final List<String> images =
                List<String>.from(postData['images'] ?? []);
                final List<String> likes =
                List<String>.from(postData['likes'] ?? []);
                final String caption = (postData['caption'] ?? '').toString();
                final String postUid = (postData['uid'] ?? '').toString();
                final Timestamp? timestamp = postData['timestamp'] as Timestamp?;
                final bool isLiked = likes.contains(provider.currentUid);

                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2B2D31),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StreamBuilder<DocumentSnapshot>(
                            stream: provider.getUser(postUid),
                            builder: (context, userSnapshot) {
                              if (!userSnapshot.hasData ||
                                  !userSnapshot.data!.exists) {
                                return const SizedBox();
                              }

                              final userData = userSnapshot.data!.data()
                              as Map<String, dynamic>;

                              final String name =
                              (userData['name'] ?? '').toString();
                              final String profilePic =
                              (userData['profilePic'] ?? '').toString();
                              final bool isNetwork =
                              profilePic.startsWith('http');

                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundImage: isNetwork
                                      ? NetworkImage(profilePic)
                                      : const AssetImage(
                                      'assets/img/default_profile.png')
                                  as ImageProvider,
                                ),
                                title: Text(
                                  name,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                subtitle: Text(
                                  timestamp != null
                                      ? timestamp.toDate().toLocal().toString()
                                      : "Just now",
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              );
                            },
                          ),
                          if (caption.isNotEmpty)
                            Padding(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                caption,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          if (images.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  images[0],
                                  errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () =>
                                    provider.togglePostLike(provider.postId, likes),
                                icon: Icon(
                                  isLiked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isLiked ? Colors.red : Colors.white,
                                ),
                              ),
                              Text(
                                "${likes.length}",
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Comments",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    StreamBuilder<QuerySnapshot>(
                      stream: provider.getMainComments(),
                      builder: (context, commentSnapshot) {
                        if (commentSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (!commentSnapshot.hasData ||
                            commentSnapshot.data!.docs.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              "No comments yet",
                              style: TextStyle(color: Colors.white70),
                            ),
                          );
                        }

                        final comments = commentSnapshot.data!.docs;

                        return Column(
                          children: comments.map((doc) {
                            return CommentTile(commentDoc: doc);
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 100),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: const Color(0xFF1E1F22),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: provider.commentController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Write a comment...",
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF2B2D31),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: provider.addComment,
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}