import ActivityKit
import Foundation

/// Presentation only. No profile, puff counts, credentials, or health data leave Drift.
@available(iOS 16.2, *)
struct QuickAccessAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var message: String = "Como você está agora?"
  }
  let requestID: String
}

enum QuickAccessLink {
  static let scheme = "br.com.desvape.desvape"
  static func url(_ action: String, requestID: String = UUID().uuidString) -> URL {
    var parts = URLComponents()
    parts.scheme = scheme
    parts.host = "quick-access"
    parts.path = "/\(action)"
    parts.queryItems = [URLQueryItem(name: "id", value: requestID)]
    return parts.url!
  }

  static func accepts(_ url: URL) -> Bool {
    guard url.scheme == scheme && url.host == "quick-access" &&
      ["/puff", "/craving"].contains(url.path) && url.user == nil &&
      url.port == nil && url.fragment == nil,
      let parts = URLComponents(url: url, resolvingAgainstBaseURL: false)
    else { return false }
    let ids = (parts.queryItems ?? []).filter { $0.name == "id" }
    return ids.count == 1 && UUID(uuidString: ids[0].value ?? "") != nil
  }
}
