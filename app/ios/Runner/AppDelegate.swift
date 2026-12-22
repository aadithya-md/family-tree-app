import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "FaceFinder")!
    FlutterMethodChannel(name: "family_tree/faces", binaryMessenger: registrar.messenger()).setMethodCallHandler(FaceFinder.handle)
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
    #if targetEnvironment(simulator)
      // The simulator has no neural engine for Vision; real iPhones and iPads do.
      request.usesCPUOnly = true
    #endif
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
