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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "TextRecognitionChannel") {
      TextRecognitionChannel.register(with: registrar)
    }
  }
}

/// On-device text recognition with Apple Vision. Used for nutrition labels
/// (live camera frames and photos). Returns recognised text pieces with
/// normalised bounding boxes (origin top-left) so Dart can rebuild rows.
final class TextRecognitionChannel {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "befit/text_recognition", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterError(code: "args", message: "Missing arguments", details: nil))
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          let handler: VNImageRequestHandler
          switch call.method {
          case "recognizeFile":
            guard let path = args["path"] as? String, let image = UIImage(contentsOfFile: path), let cg = image.cgImage
            else { throw NSError(domain: "text", code: 1, userInfo: [NSLocalizedDescriptionKey: "Cannot open image"]) }
            handler = VNImageRequestHandler(cgImage: cg, orientation: Self.orientation(image.imageOrientation))
          case "recognizeBgra":
            guard let data = args["bytes"] as? FlutterStandardTypedData,
              let width = args["width"] as? Int, let height = args["height"] as? Int,
              let bytesPerRow = args["bytesPerRow"] as? Int
            else { throw NSError(domain: "text", code: 2, userInfo: [NSLocalizedDescriptionKey: "Bad frame"]) }
            let rotation = args["rotation"] as? Int ?? 90
            let buffer = try Self.pixelBuffer(data.data, width: width, height: height, bytesPerRow: bytesPerRow)
            handler = VNImageRequestHandler(cvPixelBuffer: buffer, orientation: rotation == 90 ? .right : .up)
          default:
            DispatchQueue.main.async { result(FlutterMethodNotImplemented) }
            return
          }
          let pieces = try Self.recognize(handler, fast: call.method == "recognizeBgra")
          DispatchQueue.main.async { result(pieces) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(code: "vision", message: error.localizedDescription, details: nil))
          }
        }
      }
    }
  }

  private static func recognize(_ handler: VNImageRequestHandler, fast: Bool) throws -> [[String: Any]] {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = false
    request.minimumTextHeight = fast ? 0.012 : 0
    // Labels are often in several European languages at once.
    request.recognitionLanguages = ["en-US", "de-DE", "fr-FR", "it-IT", "es-ES", "pt-BR"]
    try handler.perform([request])
    return (request.results ?? []).compactMap { obs in
      guard let top = obs.topCandidates(1).first else { return nil }
      let b = obs.boundingBox  // normalised, origin bottom-left
      return ["text": top.string, "x": b.minX, "y": 1 - b.maxY, "w": b.width, "h": b.height]
    }
  }

  private static func pixelBuffer(_ data: Data, width: Int, height: Int, bytesPerRow: Int) throws -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(
      kCFAllocatorDefault, width, height, kCVPixelFormatType_32BGRA, nil, &buffer)
    guard status == kCVReturnSuccess, let pb = buffer else {
      throw NSError(domain: "text", code: 3, userInfo: [NSLocalizedDescriptionKey: "Cannot allocate frame"])
    }
    CVPixelBufferLockBaseAddress(pb, [])
    defer { CVPixelBufferUnlockBaseAddress(pb, []) }
    let dst = CVPixelBufferGetBaseAddress(pb)!
    let dstRow = CVPixelBufferGetBytesPerRow(pb)
    data.withUnsafeBytes { (src: UnsafeRawBufferPointer) in
      for row in 0..<height {
        memcpy(dst + row * dstRow, src.baseAddress! + row * bytesPerRow, min(dstRow, bytesPerRow))
      }
    }
    return pb
  }

  private static func orientation(_ o: UIImage.Orientation) -> CGImagePropertyOrientation {
    switch o {
    case .up: return .up
    case .down: return .down
    case .left: return .left
    case .right: return .right
    case .upMirrored: return .upMirrored
    case .downMirrored: return .downMirrored
    case .leftMirrored: return .leftMirrored
    case .rightMirrored: return .rightMirrored
    @unknown default: return .up
    }
  }
}
