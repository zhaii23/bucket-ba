import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../providers/post_comments_provider.dart';

class CommentTile extends StatefulWidget {
  final QueryDocumentSnapshot commentDoc;

  const CommentTile({
    super.key,
    required this.commentDoc,
  });

  @override
  State<CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<CommentTile> {
  bool showReplyField = false;
  final TextEditingController replyController = TextEditingController();

  @override
  void dispose() {
    replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PostCommentsProvider>();

    final data = widget.commentDoc.data() as Map<String, dynamic>;
    final String commentId = widget.commentDoc.id;
    final String uid = (data['uid'] ?? '').toString();
    final String text = (data['text'] ?? '').toString();
    final Timestamp? timestamp = data['timestamp'] as Timestamp?;
    final List<String> likes = List<String>.from(data['likes'] ?? []);
    final bool isLiked = likes.contains(provider.currentUid);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2D31),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: provider.getUser(uid),
            builder: (context, userSnapshot) {
              if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                return const SizedBox();
              }

              final userData =
              userSnapshot.data!.data() as Map<String, dynamic>;
              final String name = (userData['name'] ?? '').toString();
              final String profilePic =
              (userData['profilePic'] ?? '').toString();
              final bool isNetwork = profilePic.startsWith('http');

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: isNetwork
                        ? NetworkImage(profilePic)
                        : const AssetImage('assets/img/default_profile.png')
                    as ImageProvider,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          timestamp != null
                              ? timestamp.toDate().toLocal().toString()
                              : "Just now",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          text,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () =>
                                  provider.toggleCommentLike(commentId, likes),
                              icon: Icon(
                                isLiked
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 20,
                                color: isLiked ? Colors.red : Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "${likes.length}",
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  showReplyField = !showReplyField;
                                });
                              },
                              child: const Text(
                                "Reply",
                                style: TextStyle(
                                  color: Colors.blueAccent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (showReplyField) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: replyController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: "Write a reply...",
                                    hintStyle: const TextStyle(
                                      color: Colors.white54,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFF1E1F22),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () async {
                                  await provider.addReply(
                                    commentId,
                                    replyController.text,
                                  );
                                  replyController.clear();
                                  setState(() {
                                    showReplyField = false;
                                  });
                                },
                                icon: const Icon(
                                  Icons.send,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        StreamBuilder<QuerySnapshot>(
                          stream: provider.getReplies(commentId),
                          builder: (context, replySnapshot) {
                            if (!replySnapshot.hasData ||
                                replySnapshot.data!.docs.isEmpty) {
                              return const SizedBox();
                            }

                            final replies = replySnapshot.data!.docs;

                            return Column(
                              children: replies.map((replyDoc) {
                                final replyData =
                                replyDoc.data() as Map<String, dynamic>;

                                final String replyId = replyDoc.id;
                                final String replyUid =
                                (replyData['uid'] ?? '').toString();
                                final String replyText =
                                (replyData['text'] ?? '').toString();
                                final Timestamp? replyTimestamp =
                                replyData['timestamp'] as Timestamp?;
                                final List<String> replyLikes =
                                List<String>.from(replyData['likes'] ?? []);
                                final bool replyIsLiked = replyLikes
                                    .contains(provider.currentUid);

                                return Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: StreamBuilder<DocumentSnapshot>(
                                    stream: provider.getUser(replyUid),
                                    builder: (context, replyUserSnapshot) {
                                      if (!replyUserSnapshot.hasData ||
                                          !replyUserSnapshot.data!.exists) {
                                        return const SizedBox();
                                      }

                                      final replyUserData =
                                      replyUserSnapshot.data!.data()
                                      as Map<String, dynamic>;

                                      final String replyName =
                                      (replyUserData['name'] ?? '')
                                          .toString();
                                      final String replyProfilePic =
                                      (replyUserData['profilePic'] ?? '')
                                          .toString();
                                      final bool replyIsNetwork =
                                      replyProfilePic.startsWith('http');

                                      return Container(
                                        margin: const EdgeInsets.only(left: 8),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1E1F22),
                                          borderRadius:
                                          BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            CircleAvatar(
                                              radius: 14,
                                              backgroundImage: replyIsNetwork
                                                  ? NetworkImage(
                                                  replyProfilePic)
                                                  : const AssetImage(
                                                  'assets/img/default_profile.png')
                                              as ImageProvider,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    replyName,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                      FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    replyTimestamp != null
                                                        ? replyTimestamp
                                                        .toDate()
                                                        .toLocal()
                                                        .toString()
                                                        : "Just now",
                                                    style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    replyText,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Row(
                                                    children: [
                                                      IconButton(
                                                        visualDensity:
                                                        VisualDensity.compact,
                                                        padding: EdgeInsets.zero,
                                                        constraints:
                                                        const BoxConstraints(),
                                                        onPressed: () => provider
                                                            .toggleCommentLike(
                                                          replyId,
                                                          replyLikes,
                                                        ),
                                                        icon: Icon(
                                                          replyIsLiked
                                                              ? Icons.favorite
                                                              : Icons
                                                              .favorite_border,
                                                          size: 18,
                                                          color: replyIsLiked
                                                              ? Colors.red
                                                              : Colors.white,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        "${replyLikes.length}",
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}