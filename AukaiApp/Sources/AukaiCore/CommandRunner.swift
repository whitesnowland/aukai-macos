import Foundation

public protocol CommandRunning: Sendable {
  func run(
    executable: String,
    arguments: [String],
    workingDirectory: URL?,
    environment: [String: String]
  ) -> CommandResult
}

public final class ProcessCommandRunner: CommandRunning, @unchecked Sendable {
  public static var standardPath: String {
    let home = NSHomeDirectory()
    return [
      "/opt/homebrew/bin",
      "/usr/local/bin",
      "\(home)/.orbstack/bin",
      "\(home)/.rd/bin",
      "/Applications/OrbStack.app/Contents/MacOS/xbin",
      "/Applications/Docker.app/Contents/Resources/bin",
      "/usr/bin",
      "/bin",
      "/usr/sbin",
      "/sbin",
    ].joined(separator: ":")
  }

  public init() {}

  public func run(
    executable: String,
    arguments: [String],
    workingDirectory: URL? = nil,
    environment: [String: String] = [:]
  ) -> CommandResult {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = [executable] + arguments

    if let workingDirectory {
      process.currentDirectoryURL = workingDirectory
    }

    var mergedEnv = ProcessInfo.processInfo.environment
    mergedEnv["PATH"] = Self.mergedPath(existing: mergedEnv["PATH"])
    for (key, value) in environment {
      mergedEnv[key] = value
    }
    process.environment = mergedEnv

    let stdoutPipe = Pipe()
    let stderrPipe = Pipe()
    process.standardOutput = stdoutPipe
    process.standardError = stderrPipe

    do {
      try process.run()
    } catch {
      return CommandResult(
        exitCode: 127,
        stdout: "",
        stderr: error.localizedDescription
      )
    }

    let stdoutData = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
    let stderrData = stderrPipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()

    let stdout = String(data: stdoutData, encoding: .utf8) ?? ""
    let stderr = String(data: stderrData, encoding: .utf8) ?? ""
    return CommandResult(
      exitCode: process.terminationStatus,
      stdout: stdout,
      stderr: stderr
    )
  }

  public static func mergedPath(existing: String?) -> String {
    guard let existing, !existing.isEmpty else {
      return standardPath
    }
    let parts = (standardPath + ":" + existing).split(separator: ":").map(String.init)
    var seen = Set<String>()
    var ordered: [String] = []
    for part in parts where !seen.contains(part) {
      seen.insert(part)
      ordered.append(part)
    }
    return ordered.joined(separator: ":")
  }
}
