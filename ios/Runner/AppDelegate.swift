import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let settings = FlutterMethodChannel(name: "nimbus/settings", binaryMessenger: controller.binaryMessenger)
      settings.setMethodCallHandler { call, result in
        guard call.method == "open", let url = URL(string: UIApplication.openSettingsURLString) else {
          result(FlutterMethodNotImplemented)
          return
        }
        UIApplication.shared.open(url) { _ in result(nil) }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
