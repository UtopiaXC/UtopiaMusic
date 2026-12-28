import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let registrar = self.registrar(forPlugin: "NowPlayingHandler") {
      NowPlayingHandler.register(with: registrar)
    }

    if let controller = window?.rootViewController as? FlutterViewController {
      let exportChannel = FlutterMethodChannel(
        name: "com.utopiaxc.utopia.music/file_export",
        binaryMessenger: controller.binaryMessenger
      )
      exportChannel.setMethodCallHandler { call, result in
        guard call.method == "saveFile" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let args = call.arguments as? [String: Any],
              let typedData = args["bytes"] as? FlutterStandardTypedData else {
          result(["status": "error", "message": "Invalid arguments"])
          return
        }
        let fileName = (args["fileName"] as? String) ?? "UtopiaMusic.log"
        let fm = FileManager.default
        guard let docsUrl = fm.urls(for: .documentDirectory, in: .userDomainMask).first else {
          result(["status": "error", "message": "Documents directory unavailable"])
          return
        }
        let logsDir = docsDirOrCreate(docsUrl: docsUrl, fm: fm)
        let targetUrl = logsDir.appendingPathComponent(fileName)
        do {
          try typedData.data.write(to: targetUrl, options: .atomic)
          result(["status": "saved", "path": targetUrl.path])
        } catch {
          result(["status": "error", "message": error.localizedDescription])
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

private func docsDirOrCreate(docsUrl: URL, fm: FileManager) -> URL {
  let logsDir = docsUrl.appendingPathComponent("Logs", isDirectory: true)
  if !fm.fileExists(atPath: logsDir.path) {
    try? fm.createDirectory(at: logsDir, withIntermediateDirectories: true)
  }
  return logsDir
}