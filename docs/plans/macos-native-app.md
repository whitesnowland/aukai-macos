# Implementation Plan: Native macOS App (`1.0`)

- **Slug:** `macos-native-app`
- **Spec:** `docs/specs/macos-native-app.md`
- **Status:** `verified`
- **Date:** `2026-12-18`
- **Owner:** `whitesnowlandme@gmail.com`

---

## 1. Engineering Overview

O **Aukai 1.0** será implementado como um aplicativo macOS nativo em **Swift + SwiftUI + SwiftTerm** empacotado como bundle standalone (`dist/Aukai.app`), utilizando Swift Package Manager (`macos/AukaiApp/Package.swift`).

### Architecture and Layers
- **`AukaiCore` (Library Target — `Model` + `Service`):**
  - Encapsula toda a lógica de detecção de runtime Docker existente (`BR-01`), instalação sob demanda de Colima + Docker CLI + Docker Compose via Homebrew (`BR-02`), build automático de `aukai:latest` (`BR-03`), localização dos artefatos standalone em `Aukai.app/Contents/Resources/runtime/` (`BR-05`), detecção automática de autenticação do `agy` no volume `aukai-data` (`BR-04`) e montagem do comando PTY de sessão com `--rm` (`BR-06`, `BR-07`).
  - Utiliza o protocolo `CommandRunning` para permitir testes unitários determinísticos (`swift test`) sem depender de side effects no host.
- **`AukaiApp` (Executable Target — `UI/UX`):**
  - Janela nativa SwiftUI com barra de status e controles (reiniciar sessão, atualizar imagem preservando memórias).
  - Tela de preparação (`SetupView`) com progresso em tempo real e tratamento de erros com ação de recuperação (`BR-08`).
  - Terminal PTY dedicado via `SwiftTerm` (`LocalProcessTerminalView`) conectado diretamente ao processo oficial `docker compose run --rm aukai ...`, sem ler nem armazenar tokens OAuth (`BR-04`), com encerramento limpo ao fechar o app (`BR-07`).
- **Empacotamento Standalone (`scripts/build-macos-app.sh`):**
  - Compila o binário nativo Swift e monta `dist/Aukai.app` contendo `Contents/Info.plist`, `Contents/MacOS/Aukai` e `Contents/Resources/runtime/` (com `Dockerfile`, `.dockerignore`, `docker-compose.yml`, `assistant/`, `scripts/init-assistant.sh` e `docker/entrypoint.sh`).

## 2. Layer Stack

| Layer | Tasks | Responsibility | Depends On |
| :--- | :--- | :--- | :--- |
| `Docs` | `TASK-06` | README do app macOS e `CHANGELOG` `1.0.0` | `TASK-05` |
| `Tests` | `TASK-05` | `AukaiCoreTests` e `tests/verify-macos-app.sh` | `TASK-04` |
| `Infra` | `TASK-04` | Script de build standalone `dist/Aukai.app` | `TASK-03` |
| `UI/UX` | `TASK-03` | Janela SwiftUI e terminal PTY SwiftTerm | `TASK-02` |
| `Service` | `TASK-02` | `AukaiCore` (detecção, Colima, build e login auto) | `TASK-01` |
| `Infra` | `TASK-01` | Estrutura SwiftPM e `.gitignore` | `None` |

## 3. Implementation Flow

```mermaid
flowchart LR
    T1["TASK-01 (Infra)"] --> T2["TASK-02 (Service)"]
    T2 --> T3["TASK-03 (UI/UX)"]
    T3 --> T4["TASK-04 (Infra)"]
    T4 --> T5["TASK-05 (Tests)"]
    T5 --> T6["TASK-06 (Docs)"]
```

## 4. Tasks

### TASK-01 — SwiftPM Structure (`macos/AukaiApp/Package.swift`) and `.gitignore`

- **Task ID:** `TASK-01`
- **Layer:** `Infra`
- **Status:** `verified`
- **Depends On:** `None`
- **Spec Reference:** `BR-04`, `BR-05` em `docs/specs/macos-native-app.md`

**Technical Design:**
- Criar `.gitignore` na raiz ignorando artefatos de build (`dist/`, `macos/AukaiApp/.build/`, `.DS_Store`, `.swiftpm/`).
- Criar `macos/AukaiApp/Package.swift` (macOS 13+, Swift tools 5.9+) declarando a dependência `SwiftTerm` (`https://github.com/migueldeicaza/SwiftTerm.git`), a biblioteca `AukaiCore`, o executável `AukaiApp` e o target de testes `AukaiCoreTests`.

**Definition of Done (DoD):**
- [x] `.gitignore` criado protegendo artefatos de build Swift e `dist/`.
- [x] `macos/AukaiApp/Package.swift` resolve a dependência `SwiftTerm` e define os targets `AukaiCore`, `AukaiApp` e `AukaiCoreTests`.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-02 — `AukaiCore` Library (Detection, Colima, Build, and Auto-Login)

- **Task ID:** `TASK-02`
- **Layer:** `Service`
- **Status:** `verified`
- **Depends On:** `TASK-01`
- **Spec Reference:** `BR-01`, `BR-02`, `BR-03`, `BR-04`, `BR-05`, `BR-06`, `BR-08`, `Scenario 1`, `Scenario 2`, `Scenario 3`, `Scenario 4`, `Scenario 6` em `docs/specs/macos-native-app.md`

**Technical Design:**
- `RuntimeModels.swift`: modelos `BootstrapPhase`, `RuntimeProvider` (`orbstack`, `colima`, `dockerDesktop`, `genericDocker`), `BootstrapError` (mensagens acionáveis para ausência de Homebrew, falha de daemon, falha de build, ausência de recursos) e `RuntimeEnvironment`.
- `CommandRunner.swift`: protocolo `CommandRunning` + implementação `ProcessCommandRunner` configurando `PATH` padrão do macOS (`/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin`).
- `RuntimeManager.swift`:
  - `resolveRuntimeResourcesDirectory()`: localiza `Contents/Resources/runtime` no bundle `.app` (ou fallback para raiz do repositório em desenvolvimento) (`BR-05`).
  - `detectActiveDockerRuntime()`: verifica `docker info` + `docker compose version` e identifica se já há daemon ativo (`BR-01`).
  - `ensureRuntimeReady(progress:)`: se não houver runtime instalado, verifica `brew`, instala `colima docker docker-compose` e executa `colima start` (`BR-02`); se `colima` existir parado, executa `colima start`; se `brew` estiver ausente, retorna erro acionável (`BR-08`).
  - `ensureImageBuilt(forceRebuild:progress:)`: checa `docker image inspect aukai:latest`; se ausente (ou `forceRebuild == true`), executa `docker compose build` (`BR-03`).
  - `isAgyAuthenticatedInVolume()`: verifica de forma não-intrusiva (sem ler conteúdos de token!) apenas se existe arquivo de credenciais/sessão no volume `aukai-data` em `/home/aukai/.gemini` (`BR-04`).
- `SessionCommandBuilder.swift`:
  - Gera o comando de shell/PTY com `--rm` (e `--name` rastreável para cleanup gracioso no `⌘Q`, `BR-07`):
    - Se não autenticado: executa `docker compose run --rm --name <session> aukai sh -c 'agy login --no-browser && exec agy'` (`BR-04`, `Scenario 4`).
    - Se autenticado: executa `docker compose run --rm --name <session> aukai` (`Scenario 3`).

**Definition of Done (DoD):**
- [x] `AukaiCore` compila sem warnings críticos via `swift build`.
- [x] Nenhum método lê, armazena ou imprime conteúdos de tokens OAuth (`BR-04`).
- [x] Cobre `BR-01`–`BR-06` e `BR-08` com abstração testável (`CommandRunning`).

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-03 — Native SwiftUI Interface and Dedicated SwiftTerm Terminal (`AukaiApp`)

- **Task ID:** `TASK-03`
- **Layer:** `UI/UX`
- **Status:** `verified`
- **Depends On:** `TASK-02`
- **Spec Reference:** `BR-02`, `BR-03`, `BR-04`, `BR-06`, `BR-07`, `BR-08`, `Scenario 1`, `Scenario 3`, `Scenario 4`, `Scenario 5`, `Scenario 6` em `docs/specs/macos-native-app.md`

**Technical Design:**
- `AppViewModel.swift`: gerencia o ciclo de vida (`checking`, `installingRuntime`, `buildingImage`, `ready`, `failed`), logs de progresso, `restartSession()`, `rebuildImage()` e `cleanupActiveContainer()`.
- `SetupView.swift`: interface nativa limpa mostrando etapa atual, log de progresso e estado de erro com mensagem clara e botão *"Tentar Novamente"* (`BR-08`).
- `TerminalContainerView.swift`: `NSViewRepresentable` sobre `SwiftTerm.LocalProcessTerminalView`, iniciando o comando fornecido por `SessionCommandBuilder`, tratando redimensionamento e saída do processo, e encerrando graciosamente o container ativo ao desmontar ou fechar o app (`BR-07`).
- `MainContentView.swift`: barra superior nativa discreta (indicador de status do runtime, botão *Reiniciar Sessão*, botão *Atualizar Imagem*) + `SetupView` ou `TerminalContainerView`.
- `AukaiApp.swift`: `NSApplicationDelegate` interceptando `applicationWillTerminate` para finalizar o processo PTY e remover/parar o container da sessão sem deixar containers órfãos (`BR-07`, `Scenario 5`).

**Definition of Done (DoD):**
- [x] Target `AukaiApp` compila nativamente via `swift build`.
- [x] Terminal PTY SwiftTerm conectado diretamente ao container sem campos de token ou interceptação de OAuth.
- [x] Encerramento limpo implementado em `applicationWillTerminate` e na troca/reinício de sessão.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-04 — Standalone Bundle Packaging `dist/Aukai.app` (`scripts/build-macos-app.sh`)

- **Task ID:** `TASK-04`
- **Layer:** `Infra`
- **Status:** `verified`
- **Depends On:** `TASK-03`
- **Spec Reference:** `BR-05` em `docs/specs/macos-native-app.md`

**Technical Design:**
- Criar `scripts/build-macos-app.sh` (POSIX `sh` executável) que:
  1. Executa `swift build -c release` em `macos/AukaiApp`.
  2. Monta `dist/Aukai.app/Contents/{MacOS,Resources/runtime}`.
  3. Copia o binário `AukaiApp` para `dist/Aukai.app/Contents/MacOS/Aukai`.
  4. Gera `dist/Aukai.app/Contents/Info.plist` válido (`CFBundleIdentifier`: `com.aukai.app`, `CFBundleName`: `Aukai`, `CFBundleShortVersionString`: `1.0.0`, `LSMinimumSystemVersion`: `13.0`).
  5. Empacota `Dockerfile`, `.dockerignore`, `docker-compose.yml`, `assistant/`, `scripts/init-assistant.sh` e `docker/entrypoint.sh` dentro de `dist/Aukai.app/Contents/Resources/runtime/` (`BR-05`).

**Definition of Done (DoD):**
- [x] `scripts/build-macos-app.sh` executável (`chmod +x`) e validado com `sh -n`.
- [x] Gera `dist/Aukai.app` funcional com `Info.plist`, binário compilado e todos os artefatos de runtime embutidos em `Contents/Resources/runtime/`.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-05 — `AukaiCoreTests` Unit Tests and `tests/verify-macos-app.sh` Suite

- **Task ID:** `TASK-05`
- **Layer:** `Tests`
- **Status:** `verified`
- **Depends On:** `TASK-04`
- **Spec Reference:** `BR-01`, `BR-02`, `BR-03`, `BR-04`, `BR-05`, `BR-06`, `BR-07`, `BR-08`, `Scenario 1`, `Scenario 2`, `Scenario 3`, `Scenario 4`, `Scenario 5`, `Scenario 6` em `docs/specs/macos-native-app.md`

**Technical Design:**
- Criar `macos/AukaiApp/Tests/AukaiCoreTests/RuntimeManagerTests.swift` (XCTest com `MockCommandRunner`) validando:
  - `Scenario 1` (`BR-01`, `BR-03`): runtime existente detectado (não instala Colima) + build automático quando `aukai:latest` ausente.
  - `Scenario 2` (`BR-02`): nenhum runtime presente + Homebrew disponível → instala `colima docker docker-compose` e executa `colima start`.
  - `Scenario 3` (`BR-01`, `BR-06`): runtime ativo + `aukai:latest` existente → pula instalação/build e gera comando direto para `agy`.
  - `Scenario 4` (`BR-04`): volume sem autenticação detectado → comando PTY executa `agy login --no-browser && exec agy`.
  - `Scenario 5` (`BR-07`): `cleanupCommand` gera comando de parada/remoção limpa para o container da sessão.
  - `Scenario 6` (`BR-08`): sem Docker nem Homebrew → retorna erro claro e acionável.
- Criar `tests/verify-macos-app.sh` executando `swift test` em `macos/AukaiApp`, rodando `./scripts/build-macos-app.sh` e validando a integridade do bundle standalone `dist/Aukai.app` (binário executável, `Info.plist` válido via `plutil -lint`, todos os arquivos de `Contents/Resources/runtime/` presentes).

**Definition of Done (DoD):**
- [x] `swift test` passa 100% em `macos/AukaiApp`.
- [x] `tests/verify-macos-app.sh` (`chmod +x`) passa 100% validando build e empacotamento standalone de `dist/Aukai.app`.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-06 — macOS App Documentation in `README.md` and `CHANGELOG.md` (`1.0.0`)

- **Task ID:** `TASK-06`
- **Layer:** `Docs`
- **Status:** `verified`
- **Depends On:** `TASK-05`
- **Spec Reference:** `BR-01`, `BR-02`, `BR-04`, `BR-05` em `docs/specs/macos-native-app.md`

**Technical Design:**
- Atualizar `README.md` adicionando a seção **App macOS Nativo (`Aukai.app`)** com build (`./scripts/build-macos-app.sh`), abertura (`open dist/Aukai.app`) e resumo do fluxo de primeira execução.
- Atualizar `CHANGELOG.md` com `## [1.0.0] - 2026-12-18` registrando a entrega do aplicativo macOS nativo (`macos-native-app`: `BR-01`–`BR-08`).

**Definition of Done (DoD):**
- [x] `README.md` atualizado com instruções práticas do app macOS nativo.
- [x] `CHANGELOG.md` atualizado com a release `1.0.0` seguindo Keep a Changelog.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

## 5. Verification Plan

- **Prerequisites / Environment:** macOS 13+ com Swift Toolchain (CommandLineTools ou Xcode) e runtime Docker/Colima ativo.

### Automated Verification (Core + Container Runtime + macOS App)

```bash
./tests/verify-assistant.sh
./tests/verify-container.sh
./tests/verify-macos-app.sh
```

### Manual Verification on macOS

```bash
./scripts/build-macos-app.sh
open dist/Aukai.app
```

## 6. Verification

> Auditoria independente inspecionando código, camadas, testes e cenários BDD. Tasks mudam para `verified` na aprovação; a spec transiciona para `done` na aprovação (ou `rejected` na falha).

- [x] Todos os cenários BDD em `docs/specs/macos-native-app.md` passaram.
- [x] Nenhum comportamento não intencional ou violação da spec foi introduzido.
- [x] Plano de verificação executado e aprovado.
- [x] `CHANGELOG.md` e documentação relevante atualizados.
- **Auditor Notes:** Re-verificação independente concluída em `2026-12-18` sobre `feat/macos-native-app` (`HEAD` = `0013b05`, incluindo os commits de regressão e compatibilidade Colima/Homebrew/OrbStack `dd77cfd`, `5af44ac`, `ee7062b` e `0013b05`) com veredito **APPROVED**. Todas as subtasks (`TASK-01`–`TASK-06`), regras de negócio (`BR-01`–`BR-08`), cenários BDD (`Scenario 1`–`Scenario 6`), conformidade de ToS (`BR-04`, zero leitura/interceptação de tokens OAuth e zero uso de Antigravity SDK) e higiene de histórico (`main..HEAD` sem inclusão das 3 specs em rascunho não rastreadas) foram validados. Execução ponta a ponta das 3 suítes do Plano de Verificação aprovada sem falhas: `./tests/verify-assistant.sh` (`34/34`), `./tests/verify-container.sh` (`27/27`, com validação real em container Docker/Colima e fallback `docker-compose`) e `./tests/verify-macos-app.sh` (`15/15`, incluindo `8/8` testes Swift Testing em `AukaiCoreTests`, build `release` e validação do bundle standalone `dist/Aukai.app`).
