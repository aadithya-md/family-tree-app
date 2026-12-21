import 'dart:ui' show Rect;

/// Whether two boxes are the same face found twice: most of the smaller one lies inside the
/// other. Neighbours standing cheek to cheek overlap far less than this.
bool sameFace(Rect a, Rect b) {
  final o = a.intersect(b);
  if (o.width <= 0 || o.height <= 0) return false;
  final areaA = a.width * a.height, areaB = b.width * b.height;
  final smaller = areaA < areaB ? areaA : areaB;
  return smaller > 0 && o.width * o.height / smaller >= 0.6;
}

/// Keeps one box per face, preferring the largest.
List<Rect> distinctFaces(List<Rect> boxes) {
  final kept = <Rect>[];
  for (final b in [...boxes]..sort((a, b) => (b.width * b.height).compareTo(a.width * a.height))) {
    if (!kept.any((k) => sameFace(k, b))) kept.add(b);
  }
  return kept;
}
