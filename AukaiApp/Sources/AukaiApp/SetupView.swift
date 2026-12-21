import AukaiCore
import SwiftUI

struct SetupView: View {
  let phase: BootstrapPhase
  let logs: [String]
  let onRetry: () -> Void

  var body: some View {
    VStack(spacing: 20) {
      Spacer()

      Image(systemName: iconName)
        .font(.system(size: 44, weight: .light))
        .foregroundStyle(iconColor)

      Text("Aukai")
        .font(.largeTitle.weight(.semibold))

      if case .failed(let error) = phase {
        VStack(spacing: 10) {
          Text(error.title)
            .font(.headline)
            .foregroundStyle(.primary)

          Text(error.message)
            .font(.body)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 520)

          Text(error.suggestion)
            .font(.callout)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 520)

          Button("Tentar Novamente", action: onRetry)
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
      } else {
        VStack(spacing: 12) {
          ProgressView()
            .controlSize(.regular)

          Text(phase.statusLabel)
            .font(.headline)
            .foregroundStyle(.secondary)
        }
      }

      if !logs.isEmpty {
        ScrollView {
          VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(logs.enumerated()), id: \.offset) { _, line in
              Text(line)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
          }
          .padding(12)
        }
        .frame(maxWidth: 560, maxHeight: 160)
        .background(.quaternary.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 8))
      }

      Spacer()
    }
    .padding(32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var iconName: String {
    if case .failed = phase {
      return "exclamationmark.triangle"
    }
    return "terminal"
  }

  private var iconColor: Color {
    if case .failed = phase {
      return .orange
    }
    return .accentColor
  }
}
