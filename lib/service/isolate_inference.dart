import 'package:image/image.dart' as image_lib;
import 'dart:isolate';
import 'package:camera/camera.dart';
import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:submission/utils/image_utils.dart';

class IsolateInference {
  static const String _debugName = "TFLITE_INFERENCE";
  final ReceivePort _receivePort = ReceivePort();
  late Isolate _isolate;
  late SendPort _sendPort;
  SendPort get sendPort => _sendPort;

  Future<void> start() async {
    _isolate = await Isolate.spawn<SendPort>(
      entryPoint,
      _receivePort.sendPort,
      debugName: _debugName,
    );
    _sendPort = await _receivePort.first;
  }

  static void entryPoint(SendPort sendPort) async {
    final port = ReceivePort();
    sendPort.send(port.sendPort);

    await for (final InferenceModel isolateModel in port) {
      image_lib.Image? img;

      if (isolateModel.cameraImage != null) {
        img = ImageUtils.convertCameraImage(isolateModel.cameraImage!);
      } else if (isolateModel.imagePath != null) {
        img = await image_lib.decodeImageFile(isolateModel.imagePath!);
      }

      if (img == null) {
        isolateModel.responsePort.send({
          "error": "Gagal memuat gambar dari sumber.",
        });
        continue;
      }

      final imageMatrix = _imagePreProcessing(img, isolateModel.inputShape);

      final input = [imageMatrix];
      final output = [List<int>.filled(isolateModel.outputShape[1], 0)];
      final address = isolateModel.interpreterAddress;
      final result = _runInference(input, output, address);

      int maxScore = result.reduce((a, b) => a + b);
      final keys = isolateModel.labels;
      final values =
          result.map((e) => e.toDouble() / maxScore.toDouble()).toList();
      var classification = Map.fromIterables(keys, values);
      classification.removeWhere((key, value) => value == 0);

      isolateModel.responsePort.send(classification);
    }
  }

  static List<List<List<num>>> _imagePreProcessing(
    image_lib.Image img,
    List<int> inputShape,
  ) {
    image_lib.Image imageInput = image_lib.copyResize(
      img,
      width: inputShape[1],
      height: inputShape[2],
    );

    if (Platform.isAndroid) {
      imageInput = image_lib.copyRotate(imageInput, angle: 90);
    }

    final imageMatrix = List.generate(
      imageInput.height,
      (y) => List.generate(imageInput.width, (x) {
        final pixel = imageInput.getPixel(x, y);
        return [pixel.r, pixel.g, pixel.b];
      }),
    );
    return imageMatrix;
  }

  static List<int> _runInference(
    List<List<List<List<num>>>> input,
    List<List<int>> output,
    int interpreterAddress,
  ) {
    Interpreter interpreter = Interpreter.fromAddress(interpreterAddress);
    interpreter.run(input, output);
    return output.first;
  }

  Future<void> close() async {
    _isolate.kill();
    _receivePort.close();
  }
}

class InferenceModel {
  CameraImage? cameraImage;
  String? imagePath;
  int interpreterAddress;
  List<String> labels;
  List<int> inputShape;
  List<int> outputShape;
  late SendPort responsePort;

  InferenceModel(
    this.cameraImage,
    this.interpreterAddress,
    this.labels,
    this.inputShape,
    this.outputShape, {
    this.imagePath,
  });
}
