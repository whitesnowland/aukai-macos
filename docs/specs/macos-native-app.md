# Native macOS App (`1.0`)

- **Slug:** `macos-native-app`
- **Status:** `done`
- **Depends On:** `docs/specs/docker-runtime.md`
- **Date:** `2026-12-18`
- **Owner:** `whitesnowlandme@gmail.com`

---

## 1. Context and Objective

Entregar a primeira versão **`1.0`** do **Aukai** como um **aplicativo macOS nativo** (Swift + SwiftUI + SwiftTerm) que oferece uma janela própria com **terminal dedicado** conectado diretamente ao container do assistente (`docs/specs/docker-runtime.md`).

Na primeira execução, o aplicativo deve verificar automaticamente as dependências do ambiente no macOS — aproveitando qualquer runtime compatível com Docker já instalado (OrbStack, Colima, Docker Desktop) ou instalando **Colima + Docker CLI** (100% open-source via Homebrew) quando nenhum estiver presente —, construir a imagem do assistente se necessário e iniciar a sessão do Aukai diretamente no terminal embutido. Toda interação e autenticação (`agy login --no-browser`) ocorre diretamente no terminal oficial do `agy` dentro do container, garantindo total aderência aos Termos de Uso do Antigravity sem que o app intercepte ou armazene tokens OAuth.

## 2. Scope

### In Scope
- Aplicativo macOS nativo construído em **Swift + SwiftUI + SwiftTerm** (terminal PTY nativo dedicado embutido na janela).
- Fluxo de **verificação e preparação na primeira execução** (onboarding de ambiente):
  - Detectar se um runtime compatível com Docker (`docker` + `docker compose` + daemon ativo) já está disponível (OrbStack, Colima, Docker Desktop).
  - Caso nenhum runtime esteja instalado, instalar automaticamente **Colima + Docker CLI + Docker Compose** via Homebrew (com progresso visível ao usuário) e iniciar o engine (`colima start`).
  - Caso o Homebrew não esteja disponível, exibir instrução clara e objetiva para o usuário sem falhar silenciosamente.
  - Verificar se a imagem `aukai:latest` existe; se não existir, executar o build (`docker compose build`) exibindo progresso.
- **Empacotamento standalone (`Aukai.app`):** embutir os artefatos do container (`Dockerfile`, `.dockerignore`, `docker-compose.yml`, `assistant/`, `scripts/init-assistant.sh` e `docker/entrypoint.sh`) dentro de `Aukai.app/Contents/Resources/` para que o aplicativo funcione de forma independente (ex.: em `/Applications`), sem depender do repositório clonado.
- **Janela principal com terminal dedicado (SwiftTerm):**
  - Conectar o PTY diretamente à execução do container (`docker compose run --rm aukai`), mantendo a persistência do volume nomeado `aukai-data` (`soul.md`, `memory.md`, `memory/` e sessão do `agy`).
  - Detectar automaticamente se o volume `aukai-data` ainda não possui sessão autenticada do `agy` e, nesse caso, iniciar automaticamente `agy login --no-browser` no terminal dedicado, seguindo para o `agy` assim que o login concluir — sem campos próprios de token nem interceptação de credenciais pelo app.
- Controles básicos nativos na janela/barra superior (ex.: status do runtime/container, reiniciar sessão do terminal, atualizar imagem do assistente preservando memórias).
- Encerramento limpo do processo/container filho ao fechar a janela ou encerrar o aplicativo macOS (sem deixar containers órfãos).

### Out of Scope (Non-Goals)
- Interface de chat customizada própria ou integração via **Agent Client Protocol (`agy acp`)** nesta versão `1.0` (evolução planejada para versões futuras após testes reais).
- Acesso remoto via `agy remote-control`, VPS ou conexão SSH.
- Interceptação, leitura, armazenamento ou proxy de tokens/códigos OAuth pelo app macOS.
- Suporte a Windows ou Linux desktop (foco exclusivo em macOS nativo).
- Distribuição na Mac App Store / notarização paga da Apple nesta primeira especificação (foco em build/execução local `.app`).

## 3. Business Rules and Edge Cases

- **`[BR-01]` Detecção Prioritária de Runtime Existente:** Ao iniciar, o app deve verificar se `docker` e `docker compose` já estão instalados e com daemon ativo (seja OrbStack, Colima ou Docker Desktop). Se já estiverem operacionais, o app **não** deve instalar outro runtime.
- **`[BR-02]` Instalação Open-Source sob Demanda (Colima):** Somente quando nenhum runtime compatível com Docker estiver instalado, o app deve provisionar **Colima + Docker CLI + Docker Compose** via Homebrew e iniciar o daemon (`colima start`), exibindo o status e o log de progresso ao usuário.
- **`[BR-03]` Build Automático da Imagem:** Antes de abrir a sessão do assistente, se a imagem `aukai:latest` não existir localmente, o app deve executar o build automaticamente usando os artefatos de `docs/specs/docker-runtime.md`, exibindo progresso e tratando falhas com mensagem acionável e opção de tentar novamente.
- **`[BR-04]` Terminal Dedicado com Detecção Automática de Login sem Interceptação de Credenciais:** Ao abrir a sessão, o app deve detectar automaticamente se o volume `aukai-data` já possui autenticação ativa do `agy`. Caso não possua, deve iniciar `agy login --no-browser` automaticamente dentro do terminal PTY dedicado (SwiftTerm) e, ao concluir o login, iniciar `agy` na sequência. O app nunca deve ler, extrair, registrar em log próprio nem armazenar tokens OAuth.
- **`[BR-05]` Empacotamento Standalone:** O bundle `Aukai.app` deve carregar todos os artefatos necessários para build e execução do container dentro de `Aukai.app/Contents/Resources/`, funcionando de forma autônoma fora do repositório de código-fonte.
- **`[BR-06]` Persistência Integral da `v0.2.0`:** Fechar e reabrir o aplicativo macOS (ou clicar em reiniciar sessão/atualizar imagem) deve preservar 100% `soul.md`, `memory.md`, `memory/*` e a autenticação do `agy` no volume nomeado `aukai-data`.
- **`[BR-07]` Encerramento Limpo de Sessão:** Ao encerrar a sessão ou fechar o aplicativo, o app deve finalizar o processo PTY/container de forma graciosa (`--rm`), evitando containers zumbis ou órfãos.
- **`[BR-08]` Tratamento de Erros de Pré-Requisitos:** Se o usuário estiver sem internet durante o setup inicial, se o Homebrew estiver ausente ou se o daemon Docker não iniciar, o app deve exibir o erro de forma clara e oferecer ação de recuperação (ex.: tentar novamente).

## 4. Non-Functional Requirements and Constraints

- **Experiência Nativa macOS:** Interface limpa em SwiftUI respeitando padrões visuais do macOS (Dark/Light Mode, atalhos padrão como `⌘C`, `⌘V`, `⌘Q`, redimensionamento fluido do terminal PTY).
- **Performance e Leveza:** App compilado nativamente em Swift (sem runtime Electron/Chromium embarcado).
- **Compatibilidade:** macOS 13+ (Ventura ou superior), Apple Silicon (`arm64`) e Intel (`x86_64`).
- **Aderência aos Termos de Uso:** Operação estritamente como terminal nativo sobre o CLI oficial `agy` dentro do container, sem uso do Antigravity SDK nem scraping/proxy de credenciais.

## 5. Acceptance Criteria (BDD / Gherkin)

- **Scenario 1 (Primeira execução com runtime Docker já instalado):**
  - **Given** o macOS já possui um runtime compatível com Docker ativo (ex.: OrbStack ou Colima) e a imagem `aukai:latest` ainda não foi construída
  - **When** o usuário abre o app nativo Aukai pela primeira vez
  - **Then** o app detecta o runtime existente sem instalar outro, constrói `aukai:latest` exibindo progresso e abre o terminal dedicado com o assistente pronto para uso.

- **Scenario 2 (Primeira execução sem nenhum runtime Docker instalado):**
  - **Given** o macOS possui Homebrew, mas nenhum runtime Docker está instalado
  - **When** o usuário abre o app nativo Aukai e confirma o setup inicial
  - **Then** o app instala `colima`, `docker` e `docker-compose` via Homebrew, inicia o Colima, constrói `aukai:latest` e abre o terminal dedicado conectado ao assistente.

- **Scenario 3 (Uso subsequente com abertura direta e persistência):**
  - **Given** o runtime está ativo, `aukai:latest` existe e o volume `aukai-data` já contém a persona e memórias do usuário
  - **When** o usuário abre o app nativo Aukai
  - **Then** o app pula a etapa de instalação/build e abre diretamente o terminal dedicado carregando a persona e memórias previamente salvas.

- **Scenario 4 (Detecção automática de login no terminal oficial sem captura pelo app):**
  - **Given** o volume `aukai-data` ainda não possui sessão autenticada do `agy`
  - **When** o usuário abre o app nativo Aukai após o runtime e a imagem estarem prontos
  - **Then** o app detecta automaticamente a ausência de autenticação, inicia `agy login --no-browser` diretamente no terminal dedicado (sem gravar nem exibir tokens fora do PTY) e, concluído o login, inicia automaticamente o assistente `agy`.

- **Scenario 5 (Encerramento limpo sem containers órfãos):**
  - **Given** o usuário está com uma sessão ativa do Aukai aberta na janela do app macOS
  - **When** o usuário fecha o app (`⌘Q`)
  - **Then** o processo PTY e o container associado são encerrados de forma limpa sem deixar containers rodando em segundo plano.

- **Scenario 6 (Falha de pré-requisito tratada com clareza):**
  - **Given** o macOS não possui Docker nem Homebrew instalado (ou o daemon Docker falha ao iniciar)
  - **When** o usuário abre o app nativo Aukai
  - **Then** o app exibe mensagem clara explicando o pré-requisito ausente e oferece botão para tentar novamente após a correção.

## 6. Decisions and References

- **Decisões Registradas:**
  - **Stack do app macOS 1.0:** **Swift + SwiftUI + SwiftTerm** (100% nativo, open-source).
  - **Escopo da interface 1.0:** janela nativa com **terminal dedicado (PTY)** conectado ao container Docker (`docs/specs/docker-runtime.md`); chat nativo via `agy acp` fica para evoluções futuras.
  - **Estratégia de dependências:** detectar qualquer runtime Docker já ativo (OrbStack, Colima, Docker Desktop) e instalar **Colima + Docker CLI** (open-source via Homebrew) somente quando nenhum estiver presente.
  - **Empacotamento standalone:** artefatos do container (`Dockerfile`, `.dockerignore`, `docker-compose.yml`, `assistant/`, `scripts/`, `docker/`) embutidos em `Aukai.app/Contents/Resources/` para execução independente do repositório.
  - **Fluxo de primeiro login:** detecção automática de ausência de autenticação no volume `aukai-data`, disparando `agy login --no-browser` no terminal dedicado e seguindo automaticamente para `agy` após o login.
  - **Compliance / ToS:** autenticação feita exclusivamente dentro do terminal oficial do `agy`, sem interceptação de tokens pelo app.
- **Referências:** [`docs/specs/docker-runtime.md`](docker-runtime.md) · [`docs/specs/personal-assistant-core.md`](personal-assistant-core.md) · [`docs/guides/framework.md`](../guides/framework.md).
