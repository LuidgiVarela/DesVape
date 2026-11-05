import Flutter
import UIKit
import UserNotifications
import AudioToolbox

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var mascotSounds: [String: SystemSoundID] = [:]
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    if let url = launchOptions?[.url] as? URL { QuickAccessBridge.shared.receive(url) }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(_ app: UIApplication, open url: URL,
                            options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
    if QuickAccessBridge.shared.receive(url) { return true }
    return super.application(app, open: url, options: options)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MascotSound") else { return }
    let channel = FlutterMethodChannel(name: "desvape/mascot_sound", binaryMessenger: registrar.messenger())
    let settings = FlutterMethodChannel(name: "desvape/app_settings", binaryMessenger: registrar.messenger())
    QuickAccessBridge.shared.attach(to: registrar.messenger())
    settings.setMethodCallHandler { call, result in
      if call.method == "timeZone" { result(TimeZone.current.identifier); return }
      guard call.method == "openSettings" else { result(FlutterMethodNotImplemented); return }
      guard let url = URL(string: UIApplication.openSettingsURLString) else {
        result(FlutterError(code: "unavailable", message: nil, details: nil)); return
      }
      UIApplication.shared.open(url) { opened in
        if opened { result(nil) }
        else { result(FlutterError(code: "unavailable", message: nil, details: nil)) }
      }
    }
    for sound in mascotSounds.values { AudioServicesDisposeSystemSoundID(sound) }
    mascotSounds.removeAll()
    for name in ["happy1", "happy2", "curious", "calm", "attention", "celebrate"] {
      let asset = registrar.lookupKey(forAsset: "assets/mascot3d/sounds/\(name).wav")
      if let path = Bundle.main.path(forResource: asset, ofType: nil) {
        var sound: SystemSoundID = 0
        if AudioServicesCreateSystemSoundID(URL(fileURLWithPath: path) as CFURL, &sound) == noErr {
          mascotSounds[name] = sound
        }
      }
    }
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "play" else { result(FlutterMethodNotImplemented); return }
      if let self, let name = call.arguments as? String,
         let sound = self.mascotSounds[name], UIApplication.shared.applicationState == .active {
        // System Sound Services honors silent mode, without taking over music playback.
        AudioServicesPlaySystemSound(sound)
      }
      result(nil)
    }
  }

  deinit {
    for sound in mascotSounds.values { AudioServicesDisposeSystemSoundID(sound) }
  }
}
