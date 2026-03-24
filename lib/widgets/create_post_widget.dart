import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/current_user_provider.dart';
import '../providers/upload_image_provider.dart';

class CreatePostWidget extends StatefulWidget {
  const CreatePostWidget({super.key});

  @override
  State<CreatePostWidget> createState() => _CreatePostWidgetState();
}

class _CreatePostWidgetState extends State<CreatePostWidget> {
  final TextEditingController captionController = TextEditingController();

  bool isPosting = false;
  double uploadProgress = 0;

  @override
  void dispose() {
    captionController.dispose();
    context.read<UploadImageProvider>().clear();
    super.dispose();
  }

  Future<void> _submitPost() async {
    final uploadProvider = context.read<UploadImageProvider>();
    final currentUser = context.read<CurrentUserProvider>();
    final user = FirebaseAuth.instance.currentUser;
    final caption = captionController.text.trim();

    if (user == null) return;

    if (uploadProvider.imageBytes.isEmpty && caption.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add caption or image')),
      );
      return;
    }

    setState(() {
      isPosting = true;
      uploadProgress = 0;
    });

    try {
      final List<String> urls = [];

      if (uploadProvider.imageBytes.isNotEmpty) {
        for (int i = 0; i < uploadProvider.imageBytes.length; i++) {
          final url = await uploadProvider.uploadImage(
            bytes: uploadProvider.imageBytes[i],
            fileName: 'post_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
            uid: user.uid,
            type: UploadType.post,
          );

          urls.add(url);

          setState(() {
            uploadProgress = (i + 1) / uploadProvider.imageBytes.length;
          });
        }
      }

      await FirebaseFirestore.instance.collection('posts').add({
        'uid': user.uid,
        'caption': caption,
        'images': urls,
        'timestamp': FieldValue.serverTimestamp(),
        'likes': [],
      });

      captionController.clear();
      uploadProvider.clear();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Posted successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    if (mounted) {
      setState(() {
        isPosting = false;
        uploadProgress = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uploadProvider = context.watch<UploadImageProvider>();

    return Column(
      children: [
        TextField(
          controller: captionController,
          style: const TextStyle(color: Colors.white),
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: "What's on your mind?",
            hintStyle: TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.black26,
            border: OutlineInputBorder(borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: uploadProvider.isLoading
                    ? null
                    : () => uploadProvider.pickMultiFromGallery(),
                icon: const Icon(Icons.photo),
                label: const Text("Gallery"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: uploadProvider.isLoading
                    ? null
                    : () => uploadProvider.addSingleFromCameraForPost(),
                icon: const Icon(Icons.camera_alt),
                label: const Text("Camera"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (uploadProvider.imageBytes.isNotEmpty)
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: uploadProvider.imageBytes.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        uploadProvider.imageBytes[i],
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: GestureDetector(
                        onTap: () => uploadProvider.removeImage(i),
                        child: const CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.black54,
                          child: Icon(Icons.close,
                              size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (isPosting && uploadProvider.imageBytes.isNotEmpty) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(value: uploadProgress),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed:
            isPosting || uploadProvider.isLoading ? null : _submitPost,
            child: isPosting
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text("Post"),
          ),
        ),
      ],
    );
  }
}