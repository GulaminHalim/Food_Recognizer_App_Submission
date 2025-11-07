import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:submission/ui/result_page.dart';
import 'package:submission/service/image_classification_service.dart';
import 'package:camera/camera.dart';

class HomeController extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  File? get selectedImage => _selectedImage;

  Future<void> pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      _selectedImage = File(pickedFile.path);
      notifyListeners();
    }
  }

  void goToResultPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ResultPage()),
    );
  }
}

class ImageClassificationViewmodel extends ChangeNotifier {
  final ImageClassificationService _service;
  ImageClassificationViewmodel(this._service) {
    _service.initHelper();
  }

  Map<String, num> _classifications = {};
  Map<String, num> get classifications => Map.fromEntries(
    (_classifications.entries.toList()
          ..sort((a, b) => a.value.compareTo(b.value)))
        .reversed
        .take(3),
  );

  Future<void> runClassification(CameraImage camera) async {
    _classifications = await _service.inferenceCameraFrame(camera);
    notifyListeners();
  }

  Future<void> runClassificationFromFile(File file) async {
    _classifications = await _service.inferenceFromFile(file.path);
    notifyListeners();
  }

  Future<void> close() async {
    await _service.close();
  }
}
