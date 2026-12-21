import AukaiCore
import SwiftUI

struct MainContentView: View {
  @ObservedObject var viewModel: AppViewModel

  var body: some View {
    VStack(spacing: 0) {
      headerBar
      Divider()
      contentBody
    }
    .frame(minWidth: 760, minHeight: 520)
    .onAppear {
      if case .checkingRuntime = viewModel.phase, viewModel.logs.isEmpty {
        viewModel.start()
      }
    }
  }

  private var headerBar: some View {
    HStack(spacing: 12) {
      Circle()
        .fill(statusColor)
        .frame(width: 8, height: 8)

      Text("Aukai")
        .font(.headline)

      Text(viewModel.phase.statusLabel)
        .font(.subheadline)
        .foregroundStyle(.secondary)

      Spacer()

      Button {
        viewModel.restartSession()
      } label: {
        Label("Reiniciar Sessão", systemImage: "arrow.clockwise")
      }
      .buttonStyle(.bordered)
      .controlSize(.small)
      .disabled(isBusy)

      Button {
        viewModel.rebuildImage()
      } label: {
        Label("Atualizar Imagem", systemImage: "shippingbox")
      }
      .buttonStyle(.bordered)
      .controlSize(.small)
      .disabled(isBusy)
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 10)
    .background(.bar)
  }

  @ViewBuilder
  private var contentBody: some View {
    switch viewModel.phase {
    case .ready(let plan):
      if viewModel.sessionEnded {
        VStack(spacing: 14) {
          Image(systemName: "checkmark.circle")
            .font(.system(size: 36, weight: .light))
            .foregroundStyle(.secondary)
          Text("Sessão encerrada")
            .font(.headline)
          Text("Sua persona e memórias permanecem salvas no volume persistente.")
            .font(.subheadline)
            .foregroundStyle(.secondary)
          Button("Iniciar Nova Sessão") {
            viewModel.restartSession()
          }
          .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      } else {
        TerminalContainerView(
          plan: plan,
          onProcessTerminated: {
            viewModel.handleProcessTerminated()
          }
        )
        .id(viewModel.sessionNonce)
      }

    default:
      SetupView(
        phase: viewModel.phase,
        logs: viewModel.logs,
        onRetry: {
          viewModel.restartSession()
        }
      )
    }
  }

  private var isBusy: Bool {
    switch viewModel.phase {
    case .checkingRuntime, .installingColima, .startingColima, .buildingImage, .checkingAuth:
      return true
    case .ready, .failed:
      return false
    }
  }

  private var statusColor: Color {
    switch viewModel.phase {
    case .ready:
      return viewModel.sessionEnded ? .gray : .green
    case .failed:
      return .orange
    default:
      return .yellow
    }
  }
}
