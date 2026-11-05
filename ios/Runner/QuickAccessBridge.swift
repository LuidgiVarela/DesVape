import Flutter
import UIKit

/// A short-lived navigation mailbox, not a second data store. No background DB writes.
@MainActor
final class QuickAccessBridge {
  static let shared = QuickAccessBridge()
  private var channel: FlutterMethodChannel?
  private var pending: String?

  @discardableResult
  func receive(_ url: URL) -> Bool {
    guard QuickAccessLink.accepts(url) else { return false }
    pending = url.absoluteString
    channel?.invokeMethod("available", arguments: nil)
    if #available(iOS 17.0, *) {
      Task { await QuickAccessLifecycle.end() }
    }
    return true
  }

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "desvape/quick_access", binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { result(nil); return }
      switch call.method {
      case "takePending":
        let value = self.pending
        self.pending = nil
        result(value)
      case "end":
        if #available(iOS 17.0, *) {
          Task {
            await QuickAccessLifecycle.end()
            result(nil)
          }
        } else { result(nil) }
      default: result(FlutterMethodNotImplemented)
      }
    }
  }
}
