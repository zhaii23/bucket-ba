import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/current_user_provider.dart';
import '../widgets/create_post_widget.dart';
import '../widgets/menu_widget.dart';
import 'profile_screen.dart';
import 'post_comments_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  //this FirebaseFirestore.instance will make a Connection to Firestore
  Stream<QuerySnapshot> getFeed() {
    return FirebaseFirestore.instance
        .collection('posts')
        .orderBy('timestamp', descending: true)
        .snapshots(); //snapshots() will watch collection('posts') for real-time update
  }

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

  Stream<QuerySnapshot> getFollowingStream() {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(currentUid)
        .collection('following')
        .snapshots();
  }

  Future<List<Map<String, dynamic>>> loadFollowingUsers(
      List<QueryDocumentSnapshot> followingDocs,
      ) async {
    final List<Map<String, dynamic>> users = [];

    for (final doc in followingDocs) {
      final followedUid = doc.id;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(followedUid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;

        users.add({
          'uid': followedUid,
          'name': (data['name'] ?? '').toString(),
          'profilePic': (data['profilePic'] ?? '').toString(),
        });
      }
    }

    return users;
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<CurrentUserProvider>();

    if (currentUser.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E1F22),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final String avatarUrl = currentUser.profilePic.toString();
    final bool isNetwork = avatarUrl.startsWith('http');

    return Scaffold(
      backgroundColor: const Color(0xFF1E1F22),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        backgroundColor: const Color(0xFF1E1F22),
        title: const Text("Home"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => Container(
              padding: const EdgeInsets.all(20),
              height: MediaQuery.of(context).size.height * 0.6,
              decoration: const BoxDecoration(
                color: Color(0xFF2B2D31),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Text(
                    "Create Post",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Expanded(
                    child: CreatePostWidget(),
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFF5865F2),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      drawer: DiscordSidebar(
        selectedIndex: 0,
        currentUid: FirebaseAuth.instance.currentUser!.uid,
        onItemSelected: (index) {},
      ),
      body: Column(
        children: [
          SizedBox(
            height: 100,
            child: StreamBuilder<QuerySnapshot>(
              stream: getFollowingStream(),
              builder: (context, followingSnapshot) {
                if (followingSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!followingSnapshot.hasData ||
                    followingSnapshot.data!.docs.isEmpty) {
                  return ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileScreen(),
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundImage: isNetwork
                                    ? NetworkImage(avatarUrl)
                                    : const AssetImage(
                                    'assets/img/default_profile.png')
                                as ImageProvider,
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: 70,
                                child: Text(
                                  currentUser.name.toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final followingDocs = followingSnapshot.data!.docs;

                return FutureBuilder<List<Map<String, dynamic>>>(
                  future: loadFollowingUsers(followingDocs),
                  builder: (context, usersSnapshot) {
                    if (usersSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final followingUsers = usersSnapshot.data ?? [];

                    return ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ProfileScreen(),
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundImage: isNetwork
                                      ? NetworkImage(avatarUrl)
                                      : const AssetImage(
                                      'assets/img/default_profile.png')
                                  as ImageProvider,
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: 70,
                                  child: Text(
                                    currentUser.name.toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ...followingUsers.map((user) {
                          final String uid = user['uid'].toString();
                          final String name = user['name'].toString();
                          final String profilePic =
                          user['profilePic'].toString();
                          final bool isUserNetwork =
                          profilePic.startsWith('http');

                          return Padding(
                            padding: const EdgeInsets.all(8),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProfileScreen(uid: uid),
                                  ),
                                );
                              },
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundImage: isUserNetwork
                                        ? NetworkImage(profilePic)
                                        : const AssetImage(
                                        'assets/img/default_profile.png')
                                    as ImageProvider,
                                  ),
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: 70,
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          Expanded(

            child: StreamBuilder<QuerySnapshot>( //StreamBuilder<QuerySnapshot> watch Real-time updates to firestore to firebase
              stream: getFeed(), //if StreamBuilder<QuerySnapshot> detect change in firebase if will auto call the getfeed() function
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                //this will check if cellections(posts) have data or empty
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No posts yet",
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                //this wil store all available collected data from the collection(Posts)
                final posts = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final data = posts[index].data() as Map<String, dynamic>;
                    final postId = posts[index].id;

                    final List<String> images =
                    List<String>.from(data['images'] ?? []);
                    final List<String> likes =
                    List<String>.from(data['likes'] ?? []);
                    final bool isLiked =
                    likes.contains(FirebaseAuth.instance.currentUser!.uid);

                    //This will seperate each data in to specific type
                    final String caption = (data['caption'] ?? '').toString();
                    final Timestamp? timestamp = data['timestamp'] as Timestamp?;
                    final String postUid = (data['uid'] ?? '').toString();

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('comments')
                          .where('postId', isEqualTo: postId)
                          .snapshots(),
                      builder: (context, commentSnapshot) {
                        final int commentCount =
                            commentSnapshot.data?.docs.length ?? 0;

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
                                  if (!userSnapshot.hasData ||
                                      !userSnapshot.data!.exists) {
                                    return const SizedBox();
                                  }

                                  final userData = userSnapshot.data!.data()
                                  as Map<String, dynamic>;

                                  final String name =
                                  userData['name'].toString();
                                  final String profilePic =
                                  userData['profilePic'].toString();

                                  final bool postProfileIsNetwork =
                                  profilePic.startsWith('http');

                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ProfileScreen(uid: postUid),
                                        ),
                                      );
                                    },
                                    leading: CircleAvatar(
                                      backgroundImage: postProfileIsNetwork
                                          ? NetworkImage(profilePic)
                                          : const AssetImage(
                                          'assets/img/default_profile.png')
                                      as ImageProvider,
                                    ),
                                    title: Text(
                                      name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    subtitle: Text(
                                      timestamp != null
                                          ? timestamp
                                          .toDate()
                                          .toLocal()
                                          .toString()
                                          : "Just now",
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (caption.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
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
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => toggleLike(postId, likes),
                                    icon: Icon(
                                      isLiked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color:
                                      isLiked ? Colors.red : Colors.white,
                                    ),
                                  ),
                                  Text(
                                    "${likes.length}",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(width: 20),
                                  IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PostCommentsScreen(
                                            postId: postId,
                                          ),
                                        ),
                                      );
                                    },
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
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}