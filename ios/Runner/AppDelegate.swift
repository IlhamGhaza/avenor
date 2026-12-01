import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var isScreenProtected = false
  private var blurView: UIVisualEffectView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AvenorScreenSecurity") {
      let channel = FlutterMethodChannel(
        name: "id.avenor/screen_security",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        if call.method == "setSecure",
           let args = call.arguments as? [String: Any],
           let enabled = args["enabled"] as? Bool {
          self?.isScreenProtected = enabled
          if !enabled {
            self?.removeBlur()
          }
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  override func applicationWillResignActive(_ application: UIApplication) {
    super.applicationWillResignActive(application)
    guard isScreenProtected, let window = application.windows.first else { return }
    if blurView == nil {
      let effect = UIBlurEffect(style: .regular)
      let view = UIVisualEffectView(effect: effect)
      view.frame = window.bounds
      view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      window.addSubview(view)
      blurView = view
    }
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)
    removeBlur()
  }

  private func removeBlur() {
    blurView?.removeFromSuperview()
    blurView = nil
  }
}
