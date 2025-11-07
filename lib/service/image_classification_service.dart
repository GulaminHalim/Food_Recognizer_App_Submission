import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:submission/service/isolate_inference.dart';
import 'package:camera/camera.dart';
import 'dart:isolate';

class ImageClassificationService {
  late final IsolateInference isolateInference;

  final modelPath = 'assets/aiy.tflite';
  final labelsPath = 'assets/probability-labels-en.txt';
  late final Interpreter interpreter;
  late final List<String> labels;
  late Tensor inputTensor;
  late Tensor outputTensor;

  Future<void> _loadModel() async {
    final options =
        InterpreterOptions()
          ..useNnApiForAndroid = true
          ..useMetalDelegateForIOS = true;

    interpreter = await Interpreter.fromAsset(modelPath, options: options);
    inputTensor = interpreter.getInputTensors().first;
    outputTensor = interpreter.getOutputTensors().first;

    log(' Model loaded: input=$inputTensor, output=$outputTensor');
  }

  Future<void> _loadLabels() async {
    final labelTxt = await rootBundle.loadString(labelsPath);
    labels = labelTxt.split('\n');
  }

  Future<void> initHelper() async {
    await _loadLabels();
    await _loadModel();
    isolateInference = IsolateInference();
    await isolateInference.start();
  }

  Future<Map<String, double>> inferenceCameraFrame(
    CameraImage cameraImage,
  ) async {
    var isolateModel = InferenceModel(
      cameraImage,
      interpreter.address,
      labels,
      inputTensor.shape,
      outputTensor.shape,
    );
    ReceivePort responsePort = ReceivePort();
    isolateInference.sendPort.send(
      isolateModel..responsePort = responsePort.sendPort,
    );
    var results = await responsePort.first;
    return Map<String, double>.from(results);
  }

  Future<Map<String, double>> inferenceFromFile(String imagePath) async {
    var isolateModel = InferenceModel(
      null,
      interpreter.address,
      labels,
      inputTensor.shape,
      outputTensor.shape,
      imagePath: imagePath,
    );
    ReceivePort responsePort = ReceivePort();
    isolateInference.sendPort.send(
      isolateModel..responsePort = responsePort.sendPort,
    );
    var results = await responsePort.first;
    return Map<String, double>.from(results);
  }

  Future<void> close() async {
    await isolateInference.close();
  }
}
