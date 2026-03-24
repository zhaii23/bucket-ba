import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/current_user_provider.dart';
import '../widgets/change_cover_photo_widget.dart';
import '../widgets/change_profile_photo_widget.dart';
import '../widgets/create_post_widget.dart';
import 'post_comments_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String? uid;

  const ProfileScreen({
    super.key,
    this.uid,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentTabIndex = 0;

  Future<void> toggleLike(String postId, List likes) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    if (likes.contains(uid)) {
      await FirebaseFirestore.instance.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayRemove([uid]),
      });
    } else {
      await FirebaseFirestore.instance.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayUnion([uid]),
      });
    }
  }

  void openComments(String postId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PostCommentsScreen(postId: postId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<CurrentUserProvider>();

    if (currentUser.isLoading || currentUser.uid == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E1F22),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final String viewedUid = widget.uid ?? currentUser.uid!;
    final bool isOwnProfile = viewedUid == currentUser.uid!;

    if (isOwnProfile) {
      final username = currentUser.username;
      final name = currentUser.name;
      final bio = currentUser.bio;
      final followers = currentUser.followersCount;
      final following = currentUser.followingCount;
      final profilePic = currentUser.profilePic;
      final coverPhoto = currentUser.coverPhoto;

      return _buildProfileScaffold(
        uid: viewedUid,
        name: name,
        username: username,
        bio: bio,
        followers: followers,
        following: following,
        profilePic: profilePic,
        coverPhoto: coverPhoto,
        isOwnProfile: true,
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(viewedUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: Color(0xFF1E1F22),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.data!.exists) {
          return const Scaffold(
            backgroundColor: Color(0xFF1E1F22),
            body: Center(
              child: Text(
                'User not found.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;

        final username = (userData['username'] ?? '').toString();
        final name = (userData['name'] ?? '').toString();
        final bio = (userData['bio'] ?? '').toString();
        final followers = userData['followersCount'] ?? 0;
        final following = userData['followingCount'] ?? 0;
        final profilePic = (userData['profilePic'] ?? '').toString();
        final coverPhoto = (userData['coverPhoto'] ?? '').toString();

        return _buildProfileScaffold(
          uid: viewedUid,
          name: name,
          username: username,
          bio: bio,
          followers: followers,
          following: following,
          profilePic: profilePic,
          coverPhoto: coverPhoto,
          isOwnProfile: false,
        );
      },
    );
  }

  Widget _buildProfileScaffold({
    required String uid,
    required String name,
    required String username,
    required String bio,
    required int followers,
    required int following,
    required String profilePic,
    required String coverPhoto,
    required bool isOwnProfile,
  }) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF1E1F22),
        floatingActionButton: isOwnProfile
            ? FloatingActionButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => Container(
                padding: const EdgeInsets.all(20),
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: const BoxDecoration(
                  color: Color(0xFF2B2D31),
                  borderRadius:
                  BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: const CreatePostWidget(),
              ),
            );
          },
          backgroundColor: const Color(0xFF5865F2),
          child: const Icon(Icons.add, color: Colors.white),
        )
            : null,
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: const Color(0xFF1E1F22),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  children: [
                    GestureDetector(
                      onTap: isOwnProfile
                          ? () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => Container(
                            padding: const EdgeInsets.all(20),
                            height:
                            MediaQuery.of(context).size.height * 0.55,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2B2D31),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            child: const ChangeCoverPhotoWidget(),
                          ),
                        );
                      }
                          : null,
                      child: Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(coverPhoto),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: isOwnProfile
                            ? const Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircleAvatar(
                              backgroundColor: Colors.black38,
                              child: Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 16,
                      child: GestureDetector(
                        onTap: isOwnProfile
                            ? () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => Container(
                              padding: const EdgeInsets.all(20),
                              height:
                              MediaQuery.of(context).size.height *
                                  0.55,
                              decoration: const BoxDecoration(
                                color: Color(0xFF2B2D31),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              child: const ChangeProfilePhotoWidget(),
                            ),
                          );
                        }
                            : null,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundImage: NetworkImage(profilePic),
                            ),
                            if (isOwnProfile)
                              const Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Color(0xFF5865F2),
                                  child: Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "@$username",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      bio,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildStat(following.toString(), "Following"),
                        const SizedBox(width: 20),
                        _buildStat(followers.toString(), "Followers"),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  onTap: (index) {
                    setState(() {
                      _currentTabIndex = index;
                    });
                  },
                  indicatorColor: const Color(0xFF5865F2),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey,
                  tabs: const [
                    Tab(text: "Posts"),
                    Tab(text: "Media"),
                    Tab(text: "Likes"),
                  ],
                ),
              ),
            ),
          ],
          body: _buildCurrentTab(uid, profilePic, coverPhoto),
        ),
      ),
    );
  }

  Widget _buildCurrentTab(String uid, String profilePic, String coverPhoto) {
    if (_currentTabIndex == 0) {
      return _buildPostsTab(uid);
    }
    if (_currentTabIndex == 1) {
      return _buildMediaTab(uid, profilePic, coverPhoto);
    }
    return _buildLikesTab(uid);
  }

  Widget _buildStat(String count, String label) {
    return Row(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildPostsTab(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .where('uid', isEqualTo: uid)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              snapshot.error.toString(),
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final posts = snapshot.data!.docs;

        if (posts.isEmpty) {
          return const Center(
            child: Text(
              "No posts yet.",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: posts.length,
          itemBuilder: (_, index) {
            return _buildPostCard(posts[index]);
          },
        );
      },
    );
  }

  Widget _buildMediaTab(String uid, String profilePic, String coverPhoto) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .where('uid', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              snapshot.error.toString(),
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final posts = snapshot.data!.docs;
        final List<String> allImages = [];

        if (profilePic.isNotEmpty) {
          allImages.add(profilePic);
        }
        if (coverPhoto.isNotEmpty) {
          allImages.add(coverPhoto);
        }

        for (final post in posts) {
          final data = post.data() as Map<String, dynamic>;
          final List<String> images = List<String>.from(data['images'] ?? []);
          allImages.addAll(images);
        }

        if (allImages.isEmpty) {
          return const Center(
            child: Text(
              "No media yet.",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200, // 🔥 each item max width = 200
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: allImages.length,
          itemBuilder: (_, index) {
            return SizedBox(
              width: 200,
              height: 200,
              child: Image.network(
                allImages[index],
                fit: BoxFit.cover,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLikesTab(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .where('likes', arrayContains: uid)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              snapshot.error.toString(),
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final posts = snapshot.data!.docs;

        if (posts.isEmpty) {
          return const Center(
            child: Text(
              "No liked posts yet.",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: posts.length,
          itemBuilder: (_, index) {
            return _buildPostCard(posts[index]);
          },
        );
      },
    );
  }

  Widget _buildPostCard(QueryDocumentSnapshot postDoc) {
    final data = postDoc.data() as Map<String, dynamic>;
    final String postId = postDoc.id;

    final List<String> images = List<String>.from(data['images'] ?? []);
    final List<String> likes = List<String>.from(data['likes'] ?? []);
    final bool isLiked = likes.contains(FirebaseAuth.instance.currentUser?.uid);

    final String caption = (data['caption'] ?? '').toString();
    final Timestamp? timestamp = data['timestamp'] as Timestamp?;
    final String postUid = (data['uid'] ?? '').toString();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2D31),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(postUid)
                .snapshots(),
            builder: (context, userSnapshot) {
              String name = "Unknown User";
              String profilePic = "";

              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final userData =
                userSnapshot.data!.data() as Map<String, dynamic>;
                name = (userData['name'] ?? "Unknown User").toString();
                profilePic = (userData['profilePic'] ?? "").toString();
              }

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(profilePic),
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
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
                  height: 200,
                  width: 200,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image, color: Colors.white),
                ),
              ),
            ),
          Row(
            children: [
              IconButton(
                onPressed: () => toggleLike(postId, likes),
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? Colors.red : Colors.white,
                ),
              ),
              Text(
                "${likes.length}",
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(width: 20),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('comments')
                    .where('postId', isEqualTo: postId)
                    .snapshots(),
                builder: (context, commentSnapshot) {
                  int commentCount = 0;

                  if (commentSnapshot.hasData) {
                    commentCount = commentSnapshot.data!.docs.length;
                  }

                  return Row(
                    children: [
                      IconButton(
                        onPressed: () => openComments(postId),
                        icon: const Icon(
                          Icons.comment,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "$commentCount",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return Container(
      color: const Color(0xFF1E1F22),
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverAppBarDelegate oldDelegate) => false;
}