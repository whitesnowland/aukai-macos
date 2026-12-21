import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
  var onWillTerminate: (() -> Void)?

  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    true
  }

  func applicationWillTerminate(_ notification: Notification) {
    onWillTerminate?()
  }
}

@main
struct AukaiDesktopApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
  @StateObject private var viewModel = AppViewModel()

  var body: some Scene {
    WindowGroup("Aukai") {
      MainContentView(viewModel: viewModel)
        .onAppear {
          NSApplication.shared.setActivationPolicy(.regular)
          NSApplication.shared.activate(ignoringOtherApps: true)
          let vm = viewModel
          appDelegate.onWillTerminate = { [weak vm] in
            MainActor.assumeIsolated {
              vm?.cleanupActiveContainer()
            }
          }
        }
    }
    .defaultSize(width: 960, height: 640)
  }
}
