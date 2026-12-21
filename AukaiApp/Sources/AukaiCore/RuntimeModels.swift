import Foundation

public enum RuntimeProvider: String, Equatable, Sendable {
  case orbstack = "OrbStack"
  case colima = "Colima"
  case dockerDesktop = "Docker Desktop"
  case genericDocker = "Docker"
}

public enum ComposeCommandStyle: Equatable, Sendable {
  case dockerPlugin
  case standaloneBinary

  public var executable: String {
    switch self {
    case .dockerPlugin:
      return "docker"
    case .standaloneBinary:
      return "docker-compose"
    }
  }

  public var prefixArguments: [String] {
    switch self {
    case .dockerPlugin:
      return ["compose"]
    case .standaloneBinary:
      return []
    }
  }

  public var envArgumentsPrefix: [String] {
    [executable] + prefixArguments
  }
}

public enum BootstrapPhase: Equatable, Sendable {
  case checkingRuntime
  case installingColima
  case startingColima
  case buildingImage
  case checkingAuth
  case ready(RuntimeSessionPlan)
  case failed(BootstrapError)

  public var statusLabel: String {
    switch self {
    case .checkingRuntime:
      return "Verificando runtime de container..."
    case .installingColima:
      return "Instalando Colima e Docker CLI via Homebrew..."
    case .startingColima:
      return "Iniciando engine Colima..."
    case .buildingImage:
      return "Construindo imagem do assistente (aukai:latest)..."
    case .checkingAuth:
      return "Verificando sessão do assistente..."
    case .ready(let plan):
      return "Pronto (\(plan.provider.rawValue))"
    case .failed:
      return "Ação necessária"
    }
  }
}

public struct BootstrapError: Error, Equatable, LocalizedError, Sendable {
  public let title: String
  public let message: String
  public let suggestion: String

  public init(title: String, message: String, suggestion: String) {
    self.title = title
    self.message = message
    self.suggestion = suggestion
  }

  public var errorDescription: String? {
    "\(title): \(message) \(suggestion)"
  }
}

public struct CommandResult: Equatable, Sendable {
  public let exitCode: Int32
  public let stdout: String
  public let stderr: String

  public init(exitCode: Int32, stdout: String = "", stderr: String = "") {
    self.exitCode = exitCode
    self.stdout = stdout
    self.stderr = stderr
  }

  public var succeeded: Bool {
    exitCode == 0
  }
}

public struct RuntimeSessionPlan: Equatable, Sendable {
  public let provider: RuntimeProvider
  public let runtimeDirectory: URL
  public let containerName: String
  public let requiresLogin: Bool
  public let executable: String
  public let arguments: [String]
  public let environment: [String: String]

  public init(
    provider: RuntimeProvider,
    runtimeDirectory: URL,
    containerName: String,
    requiresLogin: Bool,
    executable: String,
    arguments: [String],
    environment: [String: String]
  ) {
    self.provider = provider
    self.runtimeDirectory = runtimeDirectory
    self.containerName = containerName
    self.requiresLogin = requiresLogin
    self.executable = executable
    self.arguments = arguments
    self.environment = environment
  }
}
