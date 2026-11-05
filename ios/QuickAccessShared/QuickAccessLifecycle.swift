import ActivityKit
import AppIntents
import Foundation

@available(iOS 17.0, *)
@MainActor
enum QuickAccessLifecycle {
  private static var starting = false

  static func start() async throws {
    guard #available(iOS 18.0, *) else { throw QuickAccessError.requiresNewerIOS }
    guard ActivityAuthorizationInfo().areActivitiesEnabled else {
      throw QuickAccessError.disabled
    }
    guard !starting else { return }
    starting = true
    defer { starting = false }
    // Replace, never stack. Transient activities end when the system dismisses them.
    // staleDate is deliberately NOT used as an expiration timer.
    await end()
    _ = try Activity<QuickAccessAttributes>.request(
      attributes: .init(requestID: UUID().uuidString),
      content: ActivityContent(state: .init(), staleDate: nil),
      pushType: nil,
      style: .transient
    )
  }

  static func end(message: String? = nil) async {
    for activity in Activity<QuickAccessAttributes>.activities {
      let content = message.map {
        ActivityContent(state: QuickAccessAttributes.ContentState(message: $0), staleDate: nil)
      }
      await activity.end(content, dismissalPolicy: .immediate)
    }
  }
}

enum QuickAccessError: Error, LocalizedError {
  case requiresNewerIOS, disabled, unavailable
  var errorDescription: String? {
    switch self {
    case .requiresNewerIOS:
      return "O acesso temporário precisa do iOS 18 ou posterior. Use o atalho ‘Abrir apoio no DesVape’."
    case .disabled:
      return "Ative as Atividades ao Vivo nos Ajustes do DesVape ou use ‘Abrir apoio no DesVape’."
    case .unavailable:
      return "Não foi possível mostrar o acesso rápido. Use o atalho ‘Abrir apoio no DesVape’."
    }
  }
}

/// Included in both targets; LiveActivityIntent executes in the main app process.
@available(iOS 17.0, *)
struct EndQuickAccessIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Encerrar acesso rápido"
  static var isDiscoverable: Bool = false
  @MainActor func perform() async throws -> some IntentResult {
    await QuickAccessLifecycle.end()
    return .result()
  }
}
