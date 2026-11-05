import AppIntents
import Foundation

@available(iOS 17.0, *)
struct StartQuickAccessIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Acesso rápido do DesVape"
  static var description = IntentDescription(
    "Mostra duas ações em uma Atividade ao Vivo temporária. Requer iOS 18 ou posterior. A apresentação depende do aparelho e do sistema."
  )
  static var openAppWhenRun: Bool = false
  @MainActor func perform() async throws -> some IntentResult {
    do { try await QuickAccessLifecycle.start() }
    catch let error as QuickAccessError { throw error }
    catch { throw QuickAccessError.unavailable }
    return .result()
  }
}

/// Official direct-open alternative: works without Dynamic Island/Live Activities.
@available(iOS 16.0, *)
struct OpenDesVapeSupportIntent: AppIntent {
  static var title: LocalizedStringResource = "Abrir apoio no DesVape"
  static var description = IntentDescription("Abre diretamente o fluxo ‘Estou com vontade agora’.")
  static var openAppWhenRun: Bool = true
  @MainActor func perform() async throws -> some IntentResult {
    QuickAccessBridge.shared.receive(QuickAccessLink.url("craving"))
    return .result()
  }
}

@available(iOS 17.0, *)
struct DesVapeShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: StartQuickAccessIntent(),
      phrases: ["Acesso rápido do \(.applicationName)"],
      shortTitle: "Acesso rápido",
      systemImageName: "sparkle"
    )
    AppShortcut(
      intent: OpenDesVapeSupportIntent(),
      phrases: ["Abrir apoio no \(.applicationName)"],
      shortTitle: "Estou com vontade",
      systemImageName: "heart"
    )
  }
}
