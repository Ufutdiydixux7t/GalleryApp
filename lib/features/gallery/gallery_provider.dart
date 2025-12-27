import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class GalleryProvider extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();
  final List<File> _images = [];

  List<File> get images => _images;

  GalleryProvider() {
    _loadImagesFromApp(); // تحميل الصور عند بدء التطبيق
  }

  Future<void> _loadImagesFromApp() async {
    final dir = await getApplicationDocumentsDirectory();
    final files = dir.listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.png'))
        .toList();
    _images.addAll(files);
    notifyListeners();
  }

  // التقاط صورة بالكاميرا
  Future<void> pickImageFromCamera() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      final savedFile = await _saveImageToApp(pickedFile);
      _images.add(savedFile);
      notifyListeners();
    }
  }

  // اختيار صورة من المعرض
  Future<void> pickImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final savedFile = await _saveImageToApp(pickedFile);
      _images.add(savedFile);
      notifyListeners();
    }
  }

  // حفظ الصورة داخل مجلد التطبيق
  Future<File> _saveImageToApp(XFile pickedFile) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.png');
    return File(pickedFile.path).copy(file.path);
  }
}