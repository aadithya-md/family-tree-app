import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart' as mlkit;

/// Finds faces on the device. Returns boxes normalized to 0..1 of the image size.
abstract interface class FaceDetector {
  bool get isAvailable;
  Future<List<Rect>> detect(String imagePath, {required int width, required int height});
  Future<void> close();
}

FaceDetector createFaceDetector() {
  if (Platform.isAndroid) return MlKitFaceDetector();
  if (Platform.isIOS || Platform.isMacOS) return const VisionFaceDetector();
  return const NoFaceDetector();
}

/// Apple's Vision, on iPhone, iPad and Mac; the code is in the Runner targets.
class VisionFaceDetector implements FaceDetector {
  const VisionFaceDetector();
  static const _channel = MethodChannel('family_tree/faces');

  @override
  bool get isAvailable => true;

  @override
  Future<List<Rect>> detect(String imagePath, {required int width, required int height}) async {
    final faces = await _channel.invokeListMethod<List<Object?>>('detect', {'path': imagePath}) ?? const [];
    final minSide = 0.03;
    return [
      for (final f in faces)
        if ((f[2] as num) >= minSide && (f[3] as num) >= minSide)
          Rect.fromLTWH((f[0] as num).toDouble(), (f[1] as num).toDouble(), (f[2] as num).toDouble(), (f[3] as num).toDouble()),
    ];
  }

  @override
  Future<void> close() async {}
}

/// ML Kit with its bundled model, accurate mode.
class MlKitFaceDetector implements FaceDetector {
  final _detector = mlkit.FaceDetector(
    options: mlkit.FaceDetectorOptions(performanceMode: mlkit.FaceDetectorMode.accurate, minFaceSize: 0.05, enableLandmarks: true),
  );

  @override
  bool get isAvailable => true;

  @override
  Future<List<Rect>> detect(String imagePath, {required int width, required int height}) async {
    final faces = await _detector.processImage(mlkit.InputImage.fromFilePath(imagePath));
    if (width <= 0 || height <= 0) return const [];
    // Accurate mode still returns the odd box on foliage or railings; a real face shows both eyes
    // and isn't tiny next to the photo.
    final minSide = 0.03 * (width < height ? width : height);
    bool plausible(mlkit.Face f) =>
        f.landmarks[mlkit.FaceLandmarkType.leftEye] != null &&
        f.landmarks[mlkit.FaceLandmarkType.rightEye] != null &&
        f.boundingBox.width >= minSide &&
        f.boundingBox.height >= minSide;
    return [
      for (final f in faces.where(plausible))
        Rect.fromLTWH(
          (f.boundingBox.left / width).clamp(0, 1),
          (f.boundingBox.top / height).clamp(0, 1),
          (f.boundingBox.width / width).clamp(0, 1),
          (f.boundingBox.height / height).clamp(0, 1),
        ),
    ];
  }

  @override
  Future<void> close() => _detector.close();
}

class NoFaceDetector implements FaceDetector {
  const NoFaceDetector();

  @override
  bool get isAvailable => false;

  @override
  Future<List<Rect>> detect(String imagePath, {required int width, required int height}) async => const [];

  @override
  Future<void> close() async {}
}
