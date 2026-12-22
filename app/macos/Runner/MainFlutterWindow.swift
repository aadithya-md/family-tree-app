import Cocoa
import FlutterMacOS
import Vision

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    let windowFrame = self.frame
    self.setFrame(windowFrame, display: true)
    self.minSize = NSSize(width: 420, height: 600)

    RegisterGeneratedPlugins(registry: flutterViewController)
    FlutterMethodChannel(name: "family_tree/faces", binaryMessenger: flutterViewController.engine.binaryMessenger)
      .setMethodCallHandler(FaceFinder.handle)

    super.awakeFromNib()
  }
}

/// Finds faces with Apple's Vision. Boxes come back as [left, top, width, height], each a fraction
/// of the upright image; a face only counts when both eyes are found, as on Android.
enum FaceFinder {
  static func detect(path: String) throws -> [[Double]] {
    let url = URL(fileURLWithPath: path)
    var orientation = CGImagePropertyOrientation.up
    if let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
      let raw = props[kCGImagePropertyOrientation] as? UInt32,
      let o = CGImagePropertyOrientation(rawValue: raw)
    {
      orientation = o
    }
    let request = VNDetectFaceLandmarksRequest()
    try VNImageRequestHandler(url: url, orientation: orientation, options: [:]).perform([request])
    return (request.results ?? []).compactMap { face in
      guard face.landmarks?.leftEye != nil, face.landmarks?.rightEye != nil else { return nil }
      let b = face.boundingBox
      return [Double(b.minX), Double(1 - b.maxY), Double(b.width), Double(b.height)]
    }
  }

  static func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "detect", let path = (call.arguments as? [String: Any])?["path"] as? String else {
      result(FlutterMethodNotImplemented)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      do {
        let faces = try detect(path: path)
        DispatchQueue.main.async { result(faces) }
      } catch {
        DispatchQueue.main.async { result(FlutterError(code: "vision", message: error.localizedDescription, details: nil)) }
      }
    }
  }
}
