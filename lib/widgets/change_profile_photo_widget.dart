import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/current_user_provider.dart';
import '../providers/upload_image_provider.dart';

class ChangeProfilePhotoWidget extends StatefulWidget {
  const ChangeProfilePhotoWidget({super.key});

  @override
  State<ChangeProfilePhotoWidget> createState() =>
      _ChangeProfilePhotoWidgetState();
}

class _ChangeProfilePhotoWidgetState extends State<ChangeProfilePhotoWidget> {
  bool isSaving = false;

  @override
  void dispose() {
    context.read<UploadImageProvider>().clear();
    super.dispose();
  }

  Future<void> _saveProfilePhoto() async {
    final uploadProvider = context.read<UploadImageProvider>();
    final currentUserProvider = context.read<CurrentUserProvider>();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    if (uploadProvider.imageBytes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image first')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final url = await uploadProvider.uploadCurrentSingleImage(
        uid: user.uid,
        type: UploadType.profile,
        fileName: 'profile.jpg',
      );

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'profilePic': url,
      });

      await currentUserProvider.refreshUser();
      uploadProvider.clear();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    if (mounted) {
      setState(() {
        isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uploadProvider = context.watch<UploadImageProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'Change Profile Photo',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: uploadProvider.isLoading
                    ? null
                    : () => uploadProvider.pickSingleFromGallery(),
                icon: const Icon(Icons.photo),
                label: const Text('Gallery'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: uploadProvider.isLoading
                    ? null
                    : () => uploadProvider.pickSingleFromCamera(),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Center(
            child: uploadProvider.imageBytes.isEmpty
                ? const Text(
              'No image selected',
              style: TextStyle(color: Colors.white70),
            )
                : Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    uploadProvider.imageBytes.first,
                    width: 180,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: GestureDetector(
                    onTap: () => uploadProvider.clear(),
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.black54,
                      child: Icon(Icons.close,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isSaving || uploadProvider.isLoading
                ? null
                : _saveProfilePhoto,
            child: isSaving
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Save Profile Photo'),
          ),
        ),
      ],
    );
  }
}