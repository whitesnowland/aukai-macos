import AppKit
import AukaiCore
import SwiftTerm
import SwiftUI

struct TerminalContainerView: NSViewRepresentable {
  let plan: RuntimeSessionPlan
  let onProcessTerminated: () -> Void

  func makeCoordinator() -> Coordinator {
    Coordinator(onProcessTerminated: onProcessTerminated)
  }

  func makeNSView(context: Context) -> LocalProcessTerminalView {
    let terminalView = LocalProcessTerminalView(frame: .zero)
    terminalView.processDelegate = context.coordinator
    terminalView.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)

    let envArray = plan.environment.map { "\($0.key)=\($0.value)" }
    terminalView.startProcess(
      executable: plan.executable,
      args: plan.arguments,
      environment: envArray,
      execName: nil,
      currentDirectory: plan.runtimeDirectory.path
    )

    DispatchQueue.main.async {
      terminalView.window?.makeFirstResponder(terminalView)
    }

    return terminalView
  }

  func updateNSView(_ nsView: LocalProcessTerminalView, context: Context) {}

  final class Coordinator: NSObject, LocalProcessTerminalViewDelegate {
    private let onProcessTerminated: () -> Void

    init(onProcessTerminated: @escaping () -> Void) {
      self.onProcessTerminated = onProcessTerminated
    }

    func sizeChanged(source: LocalProcessTerminalView, newCols: Int, newRows: Int) {}

    func setTerminalTitle(source: LocalProcessTerminalView, title: String) {}

    func hostCurrentDirectoryUpdate(source: TerminalView, directory: String?) {}

    func processTerminated(source: TerminalView, exitCode: Int32?) {
      DispatchQueue.main.async { [weak self] in
        self?.onProcessTerminated()
      }
    }
  }
}
