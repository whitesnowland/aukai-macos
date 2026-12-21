import AukaiCore
import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
  @Published var phase: BootstrapPhase = .checkingRuntime
  @Published var logs: [String] = []
  @Published var sessionNonce = UUID()
  @Published var sessionEnded = false

  private let manager: RuntimeManager
  private var activeContainerName: String?

  init(manager: RuntimeManager = RuntimeManager()) {
    self.manager = manager
  }

  func start(forceRebuild: Bool = false) {
    cleanupActiveContainer()
    sessionEnded = false
    logs.removeAll()
    phase = .checkingRuntime

    let manager = self.manager
    let updatePhase: @Sendable (BootstrapPhase) -> Void = { [weak self] newPhase in
      Task { @MainActor in
        self?.phase = newPhase
      }
    }
    let appendLog: @Sendable (String) -> Void = { [weak self] line in
      Task { @MainActor in
        self?.logs.append(line)
      }
    }

    Task.detached(priority: .userInitiated) { [weak self] in
      do {
        let plan = try manager.prepareSession(
          forceRebuild: forceRebuild,
          onPhase: updatePhase,
          onLog: appendLog
        )

        await MainActor.run { [weak self] in
          guard let self else { return }
          self.activeContainerName = plan.containerName
          self.sessionNonce = UUID()
          self.phase = .ready(plan)
        }
      } catch let error as BootstrapError {
        await MainActor.run { [weak self] in
          self?.phase = .failed(error)
        }
      } catch {
        let wrapped = BootstrapError(
          title: "Erro inesperado na inicialização",
          message: error.localizedDescription,
          suggestion: "Clique em Tentar Novamente para reiniciar a verificação."
        )
        await MainActor.run { [weak self] in
          self?.phase = .failed(wrapped)
        }
      }
    }
  }

  func restartSession() {
    start(forceRebuild: false)
  }

  func rebuildImage() {
    start(forceRebuild: true)
  }

  func handleProcessTerminated() {
    sessionEnded = true
    cleanupActiveContainer()
  }

  func cleanupActiveContainer() {
    guard let name = activeContainerName else { return }
    activeContainerName = nil
    manager.cleanupContainer(named: name)
  }
}
