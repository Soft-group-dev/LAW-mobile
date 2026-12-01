import Flutter
import PDFKit
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let documents = LegalDocuments()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LegalDocuments") {
      FlutterMethodChannel(name: "legal_ai/documents", binaryMessenger: registrar.messenger())
        .setMethodCallHandler(documents.handle)
    }
  }
}

private final class LegalDocuments: NSObject, UIDocumentPickerDelegate {
  private var result: FlutterResult?
  private var temporaryURL: URL?
  private let maxTextLength = 30_000

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "import" || call.method == "export" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard self.result == nil, let presenter = presenter() else {
      result(FlutterError(code: "picker", message: "Fayl oynasini ochib bo‘lmadi.", details: nil))
      return
    }
    let picker: UIDocumentPickerViewController
    if call.method == "import" {
      picker = UIDocumentPickerViewController(forOpeningContentTypes: [.plainText, .pdf], asCopy: true)
    } else {
      let arguments = call.arguments as? [String: String] ?? [:]
      let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
      do {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let filename = (arguments["name"] ?? "legal-ai.txt") as NSString
        let url = folder.appendingPathComponent(filename.lastPathComponent)
        try (arguments["text"] ?? "").write(to: url, atomically: true, encoding: .utf8)
        temporaryURL = folder
        picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
      } catch {
        try? FileManager.default.removeItem(at: folder)
        result(FlutterError(code: "file", message: "Faylni tayyorlab bo‘lmadi.", details: nil))
        return
      }
    }
    self.result = result
    picker.delegate = self
    presenter.present(picker, animated: true)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finish(nil)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let url = urls.first else {
      finish(nil)
      return
    }
    if temporaryURL != nil {
      finish(true)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let opened = url.startAccessingSecurityScopedResource()
      defer { if opened { url.stopAccessingSecurityScopedResource() } }
      let value: Any
      do {
        value = try self.readText(url)
      } catch {
        value = FlutterError(code: "file", message: "Faylni o‘qib bo‘lmadi.", details: nil)
      }
      DispatchQueue.main.async { self.finish(value) }
    }
  }

  private func readText(_ url: URL) throws -> String {
    if url.pathExtension.lowercased() == "pdf" {
      guard let document = PDFDocument(url: url), !document.isLocked else {
        throw CocoaError(.fileReadCorruptFile)
      }
      var text = ""
      for index in 0..<document.pageCount {
        text += (document.page(at: index)?.string ?? "") + "\n"
        if text.utf16.count > maxTextLength {
          return String(decoding: text.utf16.prefix(maxTextLength + 1), as: UTF16.self)
        }
      }
      return text
    }
    let file = try FileHandle(forReadingFrom: url)
    defer { try? file.close() }
    let data = try file.read(upToCount: (maxTextLength + 1) * 4) ?? Data()
    let text = String(decoding: data, as: UTF8.self)
    return text.hasPrefix("\u{FEFF}") ? String(text.dropFirst()) : text
  }

  private func finish(_ value: Any?) {
    let callback = result
    result = nil
    if let temporaryURL {
      try? FileManager.default.removeItem(at: temporaryURL)
      self.temporaryURL = nil
    }
    callback?(value)
  }

  private func presenter() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.first { $0.activationState == .foregroundActive }?
      .windows.first { $0.isKeyWindow }
    var controller = window?.rootViewController
    while let next = controller?.presentedViewController { controller = next }
    return controller
  }
}
