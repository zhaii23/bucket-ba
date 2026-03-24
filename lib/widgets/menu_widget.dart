import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../screens/home_screen.dart';
import '../screens/search_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';

class DiscordSidebar extends StatelessWidget {
  final int selectedIndex;
  final String currentUid;
  final Function(int) onItemSelected;

  const DiscordSidebar({
    super.key,
    required this.selectedIndex,
    required this.currentUid,
    required this.onItemSelected,
  });

  Future<List<Map<String, dynamic>>> _loadFollowingUsers() async {
    final List<Map<String, dynamic>> followingUsers = [];

    final followingSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUid)
        .collection('following')
        .get();

    for (final followingDoc in followingSnapshot.docs) {
      final followedUid = followingDoc.id;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(followedUid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;

        followingUsers.add({
          'uid': followedUid,
          'profilePic': (userData['profilePic'] ?? '').toString(),
        });
      }
    }

    return followingUsers;
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 72,
      backgroundColor: const Color(0xFF1E1F22),
      child: Column(
        children: [
          const SizedBox(height: 40),

          _buildMainIcon(context, 0, icon: Icons.home_filled),
          _buildMainIcon(context, 1, icon: Icons.person),
          _buildMainIcon(context, 2, icon: Icons.search),
          _buildMainIcon(context, 4, icon: Icons.settings),

          const Divider(color: Colors.white10),

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _loadFollowingUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Icon(Icons.error, color: Colors.red),
                  );
                }

                final followingUsers = snapshot.data ?? [];

                if (followingUsers.isEmpty) {
                  return const SizedBox();
                }

                return ListView.builder(
                  itemCount: followingUsers.length,
                  itemBuilder: (ctx, index) {
                    final user = followingUsers[index];

                    return _buildFollowingIcon(
                      ctx,
                      index + 6,
                      uid: user['uid'].toString(),
                      imageUrl: user['profilePic'].toString(),
                    );
                  },
                );
              },
            ),
          ),

          const Divider(color: Colors.white10),
        ],
      ),
    );
  }

  Widget _buildMainIcon(
      BuildContext context,
      int index, {
        required IconData icon,
      }) {
    final bool isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        onItemSelected(index);

        switch (index) {
          case 0:
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomeScreen(),
              ),
            );
            break;

          case 1:
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
            break;

          case 2:
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SearchScreen(),
              ),
            );
            break;

          case 4:
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SettingsScreen(),
              ),
            );
            break;
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSelected ? 14 : 24),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildFollowingIcon(
      BuildContext context,
      int index, {
        required String uid,
        required String imageUrl,
      }) {
    final bool isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        onItemSelected(index);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfileScreen(uid: uid),
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSelected ? 14 : 24),
          image: imageUrl.isNotEmpty
              ? DecorationImage(
            image: NetworkImage(imageUrl),
            fit: BoxFit.cover,
          )
              : null,
          color: imageUrl.isEmpty ? Colors.grey[800] : null,
        ),
        child: imageUrl.isEmpty
            ? const Icon(Icons.person, color: Colors.white)
            : null,
      ),
    );
  }
}