import AukaiCore
import Foundation
import Testing

private final class MockCommandRunner: CommandRunning, @unchecked Sendable {
  struct Invocation: Equatable {
    let executable: String
    let arguments: [String]
  }

  private let handler: (String, [String]) -> CommandResult
  private(set) var invocations: [Invocation] = []

  init(handler: @escaping (String, [String]) -> CommandResult) {
    self.handler = handler
  }

  func run(
    executable: String,
    arguments: [String],
    workingDirectory: URL?,
    environment: [String: String]
  ) -> CommandResult {
    invocations.append(Invocation(executable: executable, arguments: arguments))
    return handler(executable, arguments)
  }
}

@Suite("RuntimeManager BDD Scenarios")
struct RuntimeManagerTests {
  private let fakeRuntimeDir = URL(fileURLWithPath: "/tmp/aukai-runtime-test", isDirectory: true)

  // Scenario 1 (BR-01, BR-03): Runtime existente detectado + build automatico quando imagem ausente
  @Test("Scenario 1: runtime existente pula instalacao e faz build da imagem ausente")
  func existingRuntimeSkipsInstallAndBuildsMissingImage() throws {
    let mock = MockCommandRunner { executable, args in
      if executable == "docker" && args.first == "info" {
        return CommandResult(exitCode: 0, stdout: "OrbStack orbstack")
      }
      if executable == "docker" && args == ["compose", "version"] {
        return CommandResult(exitCode: 0, stdout: "Docker Compose version v5.5.0")
      }
      if executable == "docker" && args == ["image", "inspect", "aukai:latest"] {
        return CommandResult(exitCode: 1, stderr: "No such image")
      }
      if executable == "docker" && args == ["compose", "--project-name", "aukai", "build"] {
        return CommandResult(exitCode: 0, stdout: "built")
      }
      if executable == "docker" && args.contains("--entrypoint") {
        return CommandResult(exitCode: 0)
      }
      return CommandResult(exitCode: 0)
    }

    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)
    let plan = try manager.prepareSession()

    #expect(plan.provider == .orbstack)
    #expect(!plan.requiresLogin)
    #expect(!mock.invocations.contains { $0.executable == "brew" })
    #expect(mock.invocations.contains {
      $0.executable == "docker" && $0.arguments == ["compose", "--project-name", "aukai", "build"]
    })
  }

  // Scenario 2 (BR-02): Sem Docker mas com Homebrew -> instala Colima + Docker CLI e inicia Colima
  @Test("Scenario 2: sem runtime Docker instala e inicia Colima via Homebrew")
  func missingRuntimeInstallsAndStartsColimaViaHomebrew() throws {
    var colimaStarted = false
    let mock = MockCommandRunner { executable, args in
      if executable == "docker" && args.first == "info" {
        return colimaStarted
          ? CommandResult(exitCode: 0, stdout: "colima lima")
          : CommandResult(exitCode: 1, stderr: "Cannot connect")
      }
      if executable == "docker" && args == ["compose", "version"] {
        return colimaStarted
          ? CommandResult(exitCode: 0, stdout: "v2")
          : CommandResult(exitCode: 1)
      }
      if executable == "which" && (args == ["orbctl"] || args == ["colima"]) {
        return CommandResult(exitCode: 1)
      }
      if executable == "test" && args == ["-d", "/Applications/Docker.app"] {
        return CommandResult(exitCode: 1)
      }
      if executable == "which" && args == ["brew"] {
        return CommandResult(exitCode: 0, stdout: "/opt/homebrew/bin/brew")
      }
      if executable == "brew" && args == ["install", "colima", "docker", "docker-compose"] {
        return CommandResult(exitCode: 0)
      }
      if executable == "colima" && args == ["start"] {
        colimaStarted = true
        return CommandResult(exitCode: 0)
      }
      if executable == "docker" && args == ["image", "inspect", "aukai:latest"] {
        return CommandResult(exitCode: 0)
      }
      if executable == "docker" && args.contains("--entrypoint") {
        return CommandResult(exitCode: 0)
      }
      return CommandResult(exitCode: 0)
    }

    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)
    let plan = try manager.prepareSession()

    #expect(plan.provider == .colima)
    #expect(mock.invocations.contains {
      $0.executable == "brew" && $0.arguments == ["install", "colima", "docker", "docker-compose"]
    })
    #expect(mock.invocations.contains {
      $0.executable == "colima" && $0.arguments == ["start"]
    })
  }

  // Scenario 3 (BR-01, BR-06): Runtime ativo + imagem existente + autenticado -> abre agy direto
  @Test("Scenario 3: ambiente pronto pula build e abre assistente direto")
  func readyEnvironmentSkipsBuildAndOpensAssistantDirectly() throws {
    let mock = MockCommandRunner { executable, args in
      if executable == "docker" && args.first == "info" {
        return CommandResult(exitCode: 0, stdout: "Docker Desktop")
      }
      return CommandResult(exitCode: 0)
    }

    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)
    let plan = try manager.prepareSession()

    #expect(plan.provider == .dockerDesktop)
    #expect(!plan.requiresLogin)
    #expect(!plan.arguments.contains("agy login --no-browser && exec agy"))
    #expect(!mock.invocations.contains {
      $0.executable == "docker" && $0.arguments.contains("build")
    })
  }

  // Scenario 4 (BR-04): Volume sem autenticacao -> executa agy login --no-browser && exec agy no PTY
  @Test("Scenario 4: volume sem autenticacao dispara agy login automatico no PTY")
  func unauthenticatedVolumeTriggersAutomaticLoginCommand() throws {
    let mock = MockCommandRunner { executable, args in
      if executable == "docker" && args.first == "info" {
        return CommandResult(exitCode: 0, stdout: "OrbStack")
      }
      if executable == "docker" && args.contains("--entrypoint") {
        return CommandResult(exitCode: 1)
      }
      return CommandResult(exitCode: 0)
    }

    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)
    let plan = try manager.prepareSession()

    #expect(plan.requiresLogin)
    #expect(plan.arguments.contains("--rm"))
    #expect(plan.arguments.contains("agy login --no-browser && exec agy"))
  }

  // Scenario 5 (BR-07): Cleanup de container de sessao sem deixar orfaos
  @Test("Scenario 5: cleanup remove container ativo da sessao")
  func cleanupRemovesActiveSessionContainer() {
    let mock = MockCommandRunner { _, _ in CommandResult(exitCode: 0) }
    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)

    manager.cleanupContainer(named: "aukai-session-1234abcd")

    #expect(mock.invocations.count == 1)
    #expect(mock.invocations.first?.executable == "docker")
    #expect(mock.invocations.first?.arguments == ["rm", "-f", "aukai-session-1234abcd"])
  }

  // Scenario 6 (BR-08): Sem Docker nem Homebrew -> erro claro e acionavel
  @Test("Scenario 6: sem Docker nem Homebrew retorna erro acionavel")
  func missingDockerAndHomebrewThrowsActionableError() {
    let mock = MockCommandRunner { _, _ in CommandResult(exitCode: 1) }
    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)

    do {
      _ = try manager.prepareSession()
      Issue.record("Esperava BootstrapError quando Docker e Homebrew estao ausentes")
    } catch let error as BootstrapError {
      #expect(error.title.contains("Pré-requisito"))
      #expect(error.suggestion.contains("Homebrew"))
    } catch {
      Issue.record("Erro inesperado: \(error)")
    }
  }

  // Regressao BR-01: PATH prioriza Homebrew/Colima, inclui .orbstack/bin e nao instala Colima se OrbStack existir
  @Test("Regressao BR-01: PATH prioriza Homebrew/Colima e respeita OrbStack parado")
  func stoppedOrbStackStartsWithoutInstallingColima() throws {
    #expect(ProcessCommandRunner.standardPath.hasPrefix("/opt/homebrew/bin:"))
    #expect(ProcessCommandRunner.standardPath.contains(".orbstack/bin"))

    var orbStarted = false
    let mock = MockCommandRunner { executable, args in
      if executable == "docker" && args.first == "info" {
        return orbStarted
          ? CommandResult(exitCode: 0, stdout: "OrbStack orbstack")
          : CommandResult(exitCode: 1)
      }
      if executable == "docker" && args == ["compose", "version"] {
        return orbStarted ? CommandResult(exitCode: 0, stdout: "v5") : CommandResult(exitCode: 1)
      }
      if executable == "which" && args == ["colima"] {
        return CommandResult(exitCode: 1)
      }
      if executable == "which" && args == ["orbctl"] {
        return CommandResult(exitCode: 0, stdout: "/Users/test/.orbstack/bin/orbctl")
      }
      if executable == "orbctl" && args == ["start"] {
        orbStarted = true
        return CommandResult(exitCode: 0)
      }
      return CommandResult(exitCode: 0)
    }

    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)
    let plan = try manager.prepareSession()

    #expect(plan.provider == .orbstack)
    #expect(!mock.invocations.contains { $0.executable == "brew" })
    #expect(mock.invocations.contains { $0.executable == "orbctl" && $0.arguments == ["start"] })
  }

  // Regressao Homebrew/Colima: quando plugin `docker compose` nao existe, usa `docker-compose` standalone
  @Test("Regressao Colima: fallback automatico para binario docker-compose do Homebrew")
  func fallsBackToStandaloneDockerComposeBinary() throws {
    let mock = MockCommandRunner { executable, args in
      if executable == "docker" && args.first == "info" {
        return CommandResult(exitCode: 0, stdout: "Ubuntu 24.04.4 LTS colima")
      }
      if executable == "docker" && args == ["compose", "version"] {
        return CommandResult(exitCode: 1, stderr: "docker: unknown command: docker compose")
      }
      if executable == "docker-compose" && args == ["version"] {
        return CommandResult(exitCode: 0, stdout: "Docker Compose version 5.8.1")
      }
      if executable == "docker" && args == ["image", "inspect", "aukai:latest"] {
        return CommandResult(exitCode: 0)
      }
      if executable == "docker-compose" && args.contains("--entrypoint") {
        return CommandResult(exitCode: 0)
      }
      return CommandResult(exitCode: 0)
    }

    let manager = RuntimeManager(runner: mock, runtimeDirectory: fakeRuntimeDir)
    let plan = try manager.prepareSession()

    #expect(plan.provider == .colima)
    #expect(plan.arguments.first == "docker-compose")
    #expect(!plan.requiresLogin)
  }
}
