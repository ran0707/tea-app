// Fixed scan_service.dart with debugging and corrections

import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'dart:math' as math;

class YoloDetection {
  final String className;
  final double confidence;
  final double x; // top-left x in original image pixels
  final double y; // top-left y
  final double w; // width
  final double h; // height

  YoloDetection({
    required this.className,
    required this.confidence,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });

  @override
  String toString() =>
      'YoloDetection($className, ${(confidence * 100).toStringAsFixed(1)}%, x:$x y:$y w:$w h:$h)';
}

class PestScanService {
  late Interpreter interpreter;
  late List<String> labels;
  late List<String> usedLabels;

  final int inputSize = 640;
  final double confThreshold = 0.30; // Increased from 0.05 for better filtering
  final bool applySigmoid =
      true; // Changed to true - most YOLO exports need sigmoid

  PestScanService._();

  static Future<PestScanService> create() async {
    final s = PestScanService._();

    debugPrint('Loading TFLite model (expects [1,11,8400]) ...');

    try {
      // Load model with options for better performance
      final options = InterpreterOptions()..threads = 4;
      //..useNnapi = true; // Use Android Neural Networks API if available

      s.interpreter = await Interpreter.fromAsset(
        'assets/models/idrone_qunt_v1.tflite',
        options: options,
      );
    } catch (e) {
      debugPrint('Failed to load model with NNAPI, trying without: $e');
      s.interpreter = await Interpreter.fromAsset(
        'assets/models/idrone_qunt_v1.tflite',
      );
    }

    final rawLabels = await rootBundle.loadString('assets/models/labels.txt');
    s.labels = rawLabels
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Detailed model inspection
    final inShape = s.interpreter.getInputTensors().first.shape;
    final outShape = s.interpreter.getOutputTensors().first.shape;
    final inType = s.interpreter.getInputTensors().first.type;
    final outType = s.interpreter.getOutputTensors().first.type;

    debugPrint('Model details:');
    debugPrint('  Input: shape=$inShape type=$inType');
    debugPrint('  Output: shape=$outShape type=$outType');
    debugPrint('  Labels(${s.labels.length}): ${s.labels}');

    if (outShape.length != 3 || outShape.first != 1) {
      throw Exception(
        'Unexpected output shape: $outShape. Expected [1,11,8400].',
      );
    }

    final channels = outShape[1]; // C
    final numPreds = outShape[2]; // N
    final numClasses = channels - 5; // 4 box + 1 obj + classes

    if (numClasses <= 0) {
      throw Exception('Derived numClasses <= 0 from channels=$channels');
    }

    // Align labels to numClasses
    if (s.labels.length != numClasses) {
      debugPrint(
        '⚠️ Label count (${s.labels.length}) != numClasses ($numClasses). '
        'Using first $numClasses labels to match model output.',
      );
      s.usedLabels = s.labels.take(numClasses).toList();
    } else {
      s.usedLabels = List<String>.from(s.labels);
    }

    debugPrint(
      'Final config: channels=$channels, predictions=$numPreds, classes=$numClasses',
    );
    debugPrint('Using labels (${s.usedLabels.length}): ${s.usedLabels}');

    return s;
  }

  Future<List<YoloDetection>> detect(File imageFile) async {
    debugPrint('Starting detection for: ${imageFile.path}');

    // 1) Decode & resize with proper format handling
    final bytes = await imageFile.readAsBytes();
    var ori = img.decodeImage(bytes);

    if (ori == null) {
      throw Exception('Cannot decode image');
    }

    // Ensure RGB format (some images might be RGBA, grayscale, etc.)
    if (ori.numChannels != 3) {
      debugPrint('Converting image from ${ori.numChannels} channels to RGB');
      ori = ori.convert(numChannels: 3);
    }

    debugPrint(
      'Original image: ${ori.width}x${ori.height}, channels: ${ori.numChannels}',
    );

    final resized = img.copyResize(ori, width: inputSize, height: inputSize);
    debugPrint('Resized to: ${resized.width}x${resized.height}');

    // 2) Build input with proper normalization
    final input = _prepareInput(resized);

    // 3) Get output tensor info
    final outTensor = interpreter.getOutputTensors().first;
    final outShape = outTensor.shape;
    final C = outShape[1];
    final N = outShape[2];

    debugPrint('Preparing output buffer: [$C][$N]');

    // Allocate output buffer
    final output = List.generate(
      1,
      (_) => List.generate(C, (_) => List.filled(N, 0.0)),
    );

    // 4) Run inference with timing
    final stopwatch = Stopwatch()..start();

    try {
      interpreter.run(input, output);
      debugPrint('Inference completed in ${stopwatch.elapsedMilliseconds}ms');
    } catch (e) {
      debugPrint('Inference failed: $e');
      rethrow;
    } finally {
      stopwatch.stop();
    }

    // 5) Debug output values
    _debugOutputValues(output[0]);

    // 6) Post-process
    final detections = _postProcessCFirst(output[0], ori.width, ori.height);

    debugPrint('Found ${detections.length} detections after post-processing');
    for (var det in detections) {
      debugPrint('  $det');
    }

    return detections;
  }

List<List<List<List<double>>>> _prepareInput(img.Image image) {
    return List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (y) => List.generate(
          inputSize,
          (x) {
            final pixel = image.getPixel(x, y);
            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    );
  }

  void _debugOutputValues(List<List<double>> cByN) {
    final C = cByN.length;
    final N = cByN[0].length;

    // Sample a few predictions to check output values
    for (int i = 0; i < math.min(5, N); i++) {
      final x = cByN[0][i];
      final y = cByN[1][i];
      final w = cByN[2][i];
      final h = cByN[3][i];
      final obj = cByN[4][i];

      debugPrint('Prediction $i: x=$x, y=$y, w=$w, h=$h, obj=$obj');

      // Show first few class scores
      final classScores = <double>[];
      for (int c = 5; c < math.min(10, C); c++) {
        classScores.add(cByN[c][i]);
      }
      debugPrint('  Class scores: $classScores');
    }

    // Check for any non-zero objectness scores
    final objScores = cByN[4];
    final nonZeroObj = objScores.where((score) => score.abs() > 0.001).length;
    debugPrint('Non-zero objectness scores: $nonZeroObj / $N');

    // Find max objectness
    final maxObj = objScores.reduce(math.max);
    final minObj = objScores.reduce(math.min);
    debugPrint('Objectness range: [$minObj, $maxObj]');
  }

  List<YoloDetection> _postProcessCFirst(
    List<List<double>> cByN,
    int origW,
    int origH,
  ) {
    final C = cByN.length;
    final N = cByN[0].length;
    final numClasses = usedLabels.length;

    debugPrint('Post-processing: C=$C, N=$N, classes=$numClasses');
    debugPrint('Original image size: ${origW}x$origH');

    const int X = 0, Y = 1, W = 2, H = 3, OBJ = 4;
    final int classStart = 5;
    final int classEnd = classStart + numClasses;

    double sigmoid(double x) => 1.0 / (1.0 + math.exp(-x));

    final List<YoloDetection> detections = [];
    int candidateCount = 0;

    for (int i = 0; i < N; i++) {
      // Raw values from model
      double x = cByN[X][i];
      double y = cByN[Y][i];
      double w = cByN[W][i];
      double h = cByN[H][i];
      double rawObj = cByN[OBJ][i];

      // Apply sigmoid if needed
      final objScore = applySigmoid ? sigmoid(rawObj) : rawObj;

      // First filter by objectness
      if (objScore < confThreshold) continue;

      candidateCount++;

      // Find best class
      double bestClassScore = -1e9;
      int bestClassIdx = -1;

      for (int c = classStart; c < classEnd && c < C; c++) {
        final rawClassScore = cByN[c][i];
        final classScore = applySigmoid
            ? sigmoid(rawClassScore)
            : rawClassScore;

        if (classScore > bestClassScore) {
          bestClassScore = classScore;
          bestClassIdx = c - classStart;
        }
      }

      if (bestClassIdx < 0) continue;

      // Final confidence = objectness * class_score
      final finalConf = objScore * bestClassScore;

      if (finalConf < confThreshold) continue;

      // Convert coordinates from normalized to original image space
      // Note: YOLO typically outputs center coordinates
      final centerX = x * origW / inputSize;
      final centerY = y * origH / inputSize;
      final boxW = w * origW / inputSize;
      final boxH = h * origH / inputSize;

      // Convert center coordinates to top-left
      final topLeftX = centerX - boxW / 2;
      final topLeftY = centerY - boxH / 2;

      final className = (bestClassIdx >= 0 && bestClassIdx < usedLabels.length)
          ? usedLabels[bestClassIdx]
          : 'class_$bestClassIdx';

      detections.add(
        YoloDetection(
          className: className,
          confidence: finalConf,
          x: topLeftX,
          y: topLeftY,
          w: boxW,
          h: boxH,
        ),
      );

      debugPrint(
        'Detection added: $className (conf: ${(finalConf * 100).toStringAsFixed(1)}%)',
      );
    }

    debugPrint('Candidates passing objectness: $candidateCount');
    debugPrint('Final detections: ${detections.length}');

    // Sort by confidence and return top 5
    detections.sort((a, b) => b.confidence.compareTo(a.confidence));
    return detections.take(5).toList();
  }
}
