import Foundation

public struct SessionCommandBuilder: Sendable {
  public static let composeProjectName = "aukai"
  public static let serviceName = "aukai"

  public init() {}

  public func buildSessionPlan(
    provider: RuntimeProvider,
    composeStyle: ComposeCommandStyle = .dockerPlugin,
    runtimeDirectory: URL,
    requiresLogin: Bool,
    sessionId: String = UUID().uuidString.prefix(8).lowercased()
  ) -> RuntimeSessionPlan {
    let containerName = "aukai-session-\(sessionId)"
    var args = composeStyle.envArgumentsPrefix + [
      "--project-name",
      Self.composeProjectName,
      "run",
      "--rm",
      "--name",
      containerName,
      Self.serviceName,
    ]

    if requiresLogin {
      args += [
        "sh",
        "-c",
        "agy login --no-browser && exec agy",
      ]
    }

    var env = ProcessInfo.processInfo.environment
    env["PATH"] = ProcessCommandRunner.mergedPath(existing: env["PATH"])
    env["TERM"] = "xterm-256color"

    return RuntimeSessionPlan(
      provider: provider,
      runtimeDirectory: runtimeDirectory,
      containerName: containerName,
      requiresLogin: requiresLogin,
      executable: "/usr/bin/env",
      arguments: args,
      environment: env
    )
  }

  public func cleanupArguments(for containerName: String) -> [String] {
    ["rm", "-f", containerName]
  }
}
