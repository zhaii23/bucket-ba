import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

enum UploadType {
  post,
  profile,
  coverPhoto,
}

class UploadImageProvider extends ChangeNotifier {
  static const String cloudName = 'dyslaewz9';

  static const String postPreset = 'vibely-posts';
  static const String profilePreset = 'vibely-profiles';
  static const String coverPhotoPreset = 'vibely-cover-photos';

  final ImagePicker _picker = ImagePicker();

  final List<XFile> _images = [];
  final List<Uint8List> _imageBytes = [];

  bool _isLoading = false;

  List<XFile> get images => _images;
  List<Uint8List> get imageBytes => _imageBytes;
  bool get isLoading => _isLoading;
  bool get hasImages => _images.isNotEmpty;
  int get imageCount => _images.length;

  String getUploadPreset(UploadType type) {
    switch (type) {
      case UploadType.post:
        return postPreset;
      case UploadType.profile:
        return profilePreset;
      case UploadType.coverPhoto:
        return coverPhotoPreset;
    }
  }

  String getFolderName(UploadType type) {
    switch (type) {
      case UploadType.post:
        return 'posts';
      case UploadType.profile:
        return 'profile';
      case UploadType.coverPhoto:
        return 'cover-photos';
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<Uint8List> compressImage(Uint8List bytes) async {
    final image = img.decodeImage(bytes);
    if (image == null) return bytes;

    final resized = img.copyResize(image, width: 800);
    return Uint8List.fromList(img.encodeJpg(resized, quality: 70));
  }

  Future<void> pickMultiFromGallery() async {
    final picked = await _picker.pickMultiImage(
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );

    if (picked.isEmpty) return;

    _setLoading(true);
    try {
      final compressed = await Future.wait(
        picked.map((e) async => compressImage(await e.readAsBytes())),
      );

      _images.addAll(picked);
      _imageBytes.addAll(compressed);
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> pickSingleFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );

    if (picked == null) return;

    _setLoading(true);
    try {
      final compressed = await compressImage(await picked.readAsBytes());

      _images
        ..clear()
        ..add(picked);

      _imageBytes
        ..clear()
        ..add(compressed);

      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> pickSingleFromCamera() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );

    if (picked == null) return;

    _setLoading(true);
    try {
      final compressed = await compressImage(await picked.readAsBytes());

      _images
        ..clear()
        ..add(picked);

      _imageBytes
        ..clear()
        ..add(compressed);

      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addSingleFromCameraForPost() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );

    if (picked == null) return;

    _setLoading(true);
    try {
      final compressed = await compressImage(await picked.readAsBytes());

      _images.add(picked);
      _imageBytes.add(compressed);

      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  void removeImage(int index) {
    if (index < 0 || index >= _images.length) return;

    _images.removeAt(index);
    _imageBytes.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _images.clear();
    _imageBytes.clear();
    notifyListeners();
  }

  Future<String> uploadImage({
    required Uint8List bytes,
    required String fileName,
    required String uid,
    required UploadType type,
  }) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = getUploadPreset(type)
      ..fields['folder'] = 'users/$uid/${getFolderName(type)}'
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
        ),
      );

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Upload failed: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return data['secure_url'] as String;
  }

  Future<String> uploadCurrentSingleImage({
    required String uid,
    required UploadType type,
    String? fileName,
  }) async {
    if (_imageBytes.isEmpty) {
      throw Exception('No image selected');
    }

    final finalFileName = fileName ??
        '${getFolderName(type)}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    _setLoading(true);
    try {
      return await uploadImage(
        bytes: _imageBytes.first,
        fileName: finalFileName,
        uid: uid,
        type: type,
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<List<String>> uploadCurrentMultipleImages({
    required String uid,
    required UploadType type,
  }) async {
    if (_imageBytes.isEmpty) {
      throw Exception('No images selected');
    }

    _setLoading(true);
    try {
      final List<String> urls = [];

      for (int i = 0; i < _imageBytes.length; i++) {
        final url = await uploadImage(
          bytes: _imageBytes[i],
          fileName:
          '${getFolderName(type)}_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
          uid: uid,
          type: type,
        );
        urls.add(url);
      }

      return urls;
    } finally {
      _setLoading(false);
    }
  }
}