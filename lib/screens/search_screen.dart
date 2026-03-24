import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/current_user_provider.dart';
import '../providers/search_users_provider.dart';
import '../widgets/search_user_card.dart';
import 'profile_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchUsersProvider(),
      child: const _SearchScreenBody(),
    );
  }
}

class _SearchScreenBody extends StatefulWidget {
  const _SearchScreenBody();

  @override
  State<_SearchScreenBody> createState() => _SearchScreenBodyState();
}

class _SearchScreenBodyState extends State<_SearchScreenBody> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentUid = context.read<CurrentUserProvider>().uid;
      context.read<SearchUsersProvider>().loadUsers(currentUid);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<CurrentUserProvider>();
    final searchProvider = context.watch<SearchUsersProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF111315),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111315),
        elevation: 0,
        title: const Text(
          'Search',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: currentUser.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: searchProvider.searchUsers,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search by name or username',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon:
                const Icon(Icons.search, color: Colors.white70),
                suffixIcon: searchProvider.searchText.isNotEmpty
                    ? IconButton(
                  icon:
                  const Icon(Icons.close, color: Colors.white70),
                  onPressed: () {
                    searchController.clear();
                    searchProvider.searchUsers('');
                  },
                )
                    : null,
                filled: true,
                fillColor: const Color(0xFF1F2228),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: searchProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : searchProvider.searchText.trim().isEmpty
                ? const Center(
              child: Text(
                'Search users',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            )
                : searchProvider.results.isEmpty
                ? const Center(
              child: Text(
                'No users found',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            )
                : ListView.builder(
              itemCount: searchProvider.results.length,
              itemBuilder: (context, index) {
                final doc = searchProvider.results[index];

                return SearchUserCard(
                  doc: doc,
                  currentUid: currentUser.uid ?? '',
                  isProcessing:
                  searchProvider.isProcessing(doc.id),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ProfileScreen(uid: doc.id),
                      ),
                    );
                  },
                  onFollowTap: () {
                    final currentUid = currentUser.uid;
                    if (currentUid == null) return;

                    context
                        .read<SearchUsersProvider>()
                        .toggleFollow(
                      currentUid: currentUid,
                      targetUid: doc.id,
                      refreshCurrentUser: () async {
                        await context
                            .read<CurrentUserProvider>()
                            .refreshUser();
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