import 'dart:io';
import 'dart:ui' show Rect;

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart' as mlkit;

/// Finds faces on the device. Returns boxes normalized to 0..1 of the image size.
abstract interface class FaceDetector {
  bool get isAvailable;
  Future<List<Rect>> detect(String imagePath, {required int width, required int height});
  Future<void> close();
}

FaceDetector createFaceDetector() {
  if (Platform.isAndroid || Platform.isIOS) return MlKitFaceDetector();
  return const NoFaceDetector();
}

/// ML Kit with its bundled model, accurate mode. The plan's own face_detect plugin adds Apple
/// Vision for macOS in v3; this stays the Android and iOS implementation behind the same interface.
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
