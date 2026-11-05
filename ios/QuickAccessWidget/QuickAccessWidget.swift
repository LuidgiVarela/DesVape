import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit
#if DEBUG
import os
#endif

private enum Palette {
  static let green = Color(red: 0.07, green: 0.23, blue: 0.19)
  static let cream = Color(red: 0.97, green: 0.96, blue: 0.91)
  static let sage = Color(red: 0.72, green: 0.84, blue: 0.75)
  static let amber = Color(red: 0.94, green: 0.72, blue: 0.42)
}

@main
struct DesVapeQuickAccessBundle: WidgetBundle {
  var body: some Widget { DesVapeQuickAccessWidget() }
}

struct DesVapeQuickAccessWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: QuickAccessAttributes.self) { context in
      VStack(alignment: .leading, spacing: 12) {
        header(context.state.message)
        actions(context.attributes.requestID)
      }
      .padding(16)
      .activityBackgroundTint(Palette.green)
      .activitySystemActionForegroundColor(Palette.cream)
      .widgetURL(QuickAccessLink.url("craving", requestID: context.attributes.requestID))
    } dynamicIsland: { context in
      DynamicIsland {
        // One region below the sensor, with the system's safe content margins.
        // Do NOT budget the island's total height as if it were content height.
        DynamicIslandExpandedRegion(.bottom) {
          expandedPanel(context.state.message, id: context.attributes.requestID)
        }
      } compactLeading: {
        PenguinMark(size: 24)
      } compactTrailing: {
        Image(systemName: "sparkle").foregroundStyle(Palette.sage)
          .accessibilityLabel("Acesso rápido ativo")
      } minimal: {
        PenguinMark(size: 24)
      }
      .keylineTint(Palette.sage)
      .widgetURL(QuickAccessLink.url("craving", requestID: context.attributes.requestID))
    }
  }

  private func expandedPanel(_ message: String, id: String) -> some View {
    // Evaluate both width AND height. A vertical fallback must not solve a width
    // problem by overflowing the available height below the camera.
    ViewThatFits(in: [.horizontal, .vertical]) {
      panel(message, id: id, stacked: false, wrapLabels: false)
      panel(message, id: id, stacked: true, wrapLabels: false)
      panel(message, id: id, stacked: false, wrapLabels: true)
    }
    .padding(.horizontal, 8)
    .padding(.bottom, 4)
    .quickAccessMeasured("panel")
  }

  private func panel(_ message: String, id: String, stacked: Bool, wrapLabels: Bool) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack(spacing: 12) {
        // No clipShape/mask: the complete approved bitmap is fitted, not cropped.
        Image("Penguin48")
          .resizable().scaledToFit().frame(width: 48, height: 48)
          .accessibilityLabel("DesVape")
          .quickAccessMeasured("penguin")
        Text(message == "Como você está agora?" ? "Como você\nestá agora?" : message)
          .font(.system(size: 15, weight: .semibold, design: .rounded))
          .foregroundStyle(Palette.cream)
          .multilineTextAlignment(.leading)
          .accessibilityLabel(message)
      }
      .padding(.horizontal, 4)
      .frame(maxWidth: .infinity, alignment: .leading)

      let layout = stacked ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 8))
      layout {
        expandedAction("+ Registrar puff", kind: "puff", id: id, color: Palette.sage, wrapLabel: wrapLabels)
        expandedAction("Estou com vontade", kind: "craving", id: id, color: Palette.amber, wrapLabel: wrapLabels)
      }
    }
  }

  private func expandedAction(_ title: String, kind: String, id: String, color: Color, wrapLabel: Bool) -> some View {
    Link(destination: QuickAccessLink.url(kind, requestID: id)) {
      Text(title)
        // Glanceable, bounded typography: never shrink the whole panel to fit.
        .font(.system(size: 15, weight: .semibold, design: .rounded))
        .multilineTextAlignment(.center)
        // Unwrapped candidates advertise their actual required width to
        // ViewThatFits. Only the final compact candidate allows line wrapping.
        .fixedSize(horizontal: !wrapLabel, vertical: true)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 44)
        .foregroundStyle(Palette.green)
        .background(color, in: RoundedRectangle(cornerRadius: 12))
        .contentShape(RoundedRectangle(cornerRadius: 12))
    }
    .buttonStyle(.plain)
    .quickAccessMeasured(kind)
    .accessibilityHint(kind == "puff" ? "Abre a confirmação de registro no DesVape" : "Abre o apoio no DesVape")
  }

  private func header(_ message: String) -> some View {
    HStack(spacing: 10) {
      PenguinMark(size: 36)
      VStack(alignment: .leading, spacing: 2) {
        Text("DesVape").font(.caption).foregroundStyle(Palette.sage)
        Text(message).font(.headline).foregroundStyle(Palette.cream)
      }
      Spacer(minLength: 0)
      closeButton
    }
  }

  private var closeButton: some View {
    Button(intent: EndQuickAccessIntent()) {
      Image(systemName: "xmark").font(.system(size: 12, weight: .semibold))
        .foregroundStyle(Palette.cream).frame(width: 44, height: 44)
        .contentShape(Rectangle())
    }.buttonStyle(.plain).accessibilityLabel("Encerrar acesso rápido")
  }

  private func actions(_ id: String) -> some View {
    HStack(spacing: 8) {
      action("+ Registrar puff", kind: "puff", id: id, color: Palette.sage)
      action("Estou com vontade", kind: "craving", id: id, color: Palette.amber)
    }
  }

  private func action(_ title: String, kind: String, id: String, color: Color) -> some View {
    Link(destination: QuickAccessLink.url(kind, requestID: id)) {
      Text(title).font(.system(size: 13, weight: .semibold, design: .rounded))
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, minHeight: 44)
        .foregroundStyle(Palette.green)
        .background(color, in: RoundedRectangle(cornerRadius: 14))
    }.accessibilityHint(kind == "puff" ? "Abre a confirmação de registro no DesVape" : "Abre o apoio no DesVape")
  }
}

private extension View {
  @ViewBuilder func quickAccessMeasured(_ name: String) -> some View {
    #if DEBUG
    QuickAccessLayoutProbe(name: name) { self }
    #else
    self
    #endif
  }
}

#if DEBUG
/// Pass-through layout diagnostics, using actual WidgetKit proposals/bounds.
/// Does not impose a frame, draw an overlay or include any personal data.
private struct QuickAccessLayoutProbe: Layout {
  let name: String
  private static let logger = Logger(subsystem: "br.com.desvape.desvape", category: "QuickAccessLayout")

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    subviews.first?.sizeThatFits(proposal) ?? .zero
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    guard let content = subviews.first else { return }
    let actual = ProposedViewSize(bounds.size)
    let required = content.sizeThatFits(actual)
    let fits = required.width <= bounds.width + 0.5 && required.height <= bounds.height + 0.5
    Self.logger.debug("\(name, privacy: .public): proposed=\(String(describing: proposal), privacy: .public), bounds=\(String(describing: bounds.size), privacy: .public), required=\(String(describing: required), privacy: .public), fits=\(fits, privacy: .public)")
    content.place(at: bounds.origin, anchor: .topLeading, proposal: actual)
  }
}
#endif

private struct PenguinMark: View {
  let size: CGFloat
  var body: some View {
    Image(size > 48 ? "Penguin72" : size > 36 ? "Penguin48" : size > 24 ? "Penguin36" : "Penguin24")
      .resizable().scaledToFit().frame(width: size, height: size)
      .clipShape(RoundedRectangle(cornerRadius: size * 0.24))
      .accessibilityLabel("DesVape")
  }
}

// Native preview contexts, not a hand-drawn approximation of the island bounds.
struct QuickAccessExpandedPreviews: PreviewProvider {
  static var previews: some View {
    Group {
      preview.preferredColorScheme(.dark)
        .previewDevice(PreviewDevice(rawValue: "iPhone 15 Pro"))
        .previewDisplayName("Expandida · 6,1 polegadas · escuro")
      preview.preferredColorScheme(.light)
        .previewDevice(PreviewDevice(rawValue: "iPhone 15 Pro"))
        .previewDisplayName("Expandida · 6,1 polegadas · claro")
      preview.environment(\.dynamicTypeSize, .xxxLarge)
        .previewDevice(PreviewDevice(rawValue: "iPhone 17"))
        .previewDisplayName("Expandida · texto ampliado")
    }
  }

  private static var preview: some View {
    QuickAccessAttributes(requestID: "24000000-0000-4000-8000-000000000001")
      .previewContext(.init(), viewKind: .dynamicIsland(.expanded))
  }
}
