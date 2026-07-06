import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:path_provider/path_provider.dart';

class TFLiteDatasource {
  Interpreter? _interpreter;
  List<String>? _labels;

  Future<void> init() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/identification/model.tflite');
      final labelData = await rootBundle.loadString('assets/identification/labels.txt');
      _labels = labelData.split('\n').where((s) => s.isNotEmpty).toList();
    } catch (e) {
      print('Error initializing TFLite: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> predict(File imageFile) async {
    if (_interpreter == null || _labels == null) {
      throw Exception('Interpreter not initialized');
    }

    // Load and preprocess image
    final imageBytes = await imageFile.readAsBytes();
    final decodedImage = img.decodeImage(imageBytes);
    if (decodedImage == null) throw Exception('Could not decode image');

    final resizedImage = img.copyResize(decodedImage, width: 224, height: 224);

    // Convert to normalized float32 array
    final input = _imageToByteListFloat32(resizedImage, 224, 127.5, 127.5);

    // Output shape for most classification models is [1, num_classes]
    final output = List<double>.filled(_labels!.length, 0).reshape([1, _labels!.length]);

    _interpreter!.run(input, output);

    final List<double> results = List<double>.from(output[0]);
    int maxIdx = 0;
    double maxScore = -1.0;
    for (int i = 0; i < results.length; i++) {
      if (results[i] > maxScore) {
        maxScore = results[i];
        maxIdx = i;
      }
    }

    return {
      'label': _labels![maxIdx],
      'confidence': maxScore,
    };
  }

  Uint8List _imageToByteListFloat32(img.Image image, int inputSize, double mean, double std) {
    var convertedBytes = Float32List(1 * inputSize * inputSize * 3);
    var buffer = Float32List.view(convertedBytes.buffer);
    int pixelIndex = 0;
    for (var i = 0; i < inputSize; i++) {
      for (var j = 0; j < inputSize; j++) {
        var pixel = image.getPixel(j, i);
        buffer[pixelIndex++] = (pixel.r - mean) / std;
        buffer[pixelIndex++] = (pixel.g - mean) / std;
        buffer[pixelIndex++] = (pixel.b - mean) / std;
      }
    }
    return convertedBytes.buffer.asUint8List();
  }

  void dispose() {
    _interpreter?.close();
  }
}
