import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/current_user_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController nameController;
  late TextEditingController usernameController;
  late TextEditingController bioController;

  @override
  void initState() {
    super.initState();
    final user = context.read<CurrentUserProvider>();
    nameController = TextEditingController(text: user.name);
    usernameController = TextEditingController(text: user.username);
    bioController = TextEditingController(text: user.bio);
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<CurrentUserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 45,
              backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=3"),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text("Change Profile Photo"),
          ),
          const SizedBox(height: 20),
          TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: usernameController, decoration: const InputDecoration(labelText: "Username", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: bioController, maxLines: 3, decoration: const InputDecoration(labelText: "Bio", border: OutlineInputBorder())),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await userProvider.updateProfile({
                  'name': nameController.text.trim(),
                  'username': usernameController.text.trim(),
                  'bio': bioController.text.trim(),
                });
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile updated")));
                }
              },
              child: const Text("Save Changes"),
            ),
          ),
        ],
      ),
    );
  }
}