# Implementation Plan: User Login

- **Slug:** `user-login`
- **Spec:** `docs/examples/user-login-spec.md`
- **Status:** `verified`
- **Date:** `2026-12-14`
- **Owner:** `@maintainer`

---

## 1. Engineering Overview

Implementar autenticação por credenciais via endpoint HTTP `POST /login` emitindo tokens JWT assinados (`AuthToken { token, expiresAt }`) a partir de `LoginRequest { email, password }`, pareado com formulário de login em React armazenando o token na memória de sessão do cliente.

O trabalho é decomposto em seis tasks atômicas (`Infra`, `Model`, `Service`, `Controller`, `UI/UX`, `Tests`). `TASK-01` (`Infra`) e `TASK-02` (`Model`) possuem `Depends On: None` e executam em paralelo; `TASK-05` (`UI/UX`) é desbloqueada assim que `TASK-01` e `TASK-04` atingem `implemented`.

## 2. Layer Stack

| Layer | Tasks | Responsibility | Depends On |
| :--- | :--- | :--- | :--- |
| `UI/UX` | `TASK-05` | Componente de Formulário de Login | `TASK-01, TASK-04` |
| `Controller` | `TASK-04` | Rota `POST /login` | `TASK-03` |
| `Service` | `TASK-03` | Serviço `authService.login()` | `TASK-02` |
| `Model` | `TASK-02` | Schemas `LoginRequest` & `AuthToken` | `None` |
| `Infra` | `TASK-01` | Instalar Dependências React | `None` |
| `Tests` | `TASK-06` | Testes de Integração & E2E do Login | `TASK-05` |

## 3. Implementation Flow

```mermaid
flowchart LR
    T1["TASK-01: Instalar React (Infra)"] --> T5["TASK-05: Formulário Login (UI/UX)"]
    T2["TASK-02: Schemas (Model)"] --> T3["TASK-03: Auth Service (Service)"]
    T3 --> T4["TASK-04: Rota POST /login (Controller)"]
    T4 --> T5
    T5 --> T6["TASK-06: Testes Integração & E2E (Tests)"]
```

## 4. Tasks

### TASK-01 — Install React Dependencies

- **Task ID:** `TASK-01`
- **Layer:** `Infra`
- **Depends On:** `None`
- **Status:** `verified`
- **Spec Reference:** Section 2 (In Scope — Interface de login)

**Technical Design:**
Executar `npm install react react-dom` e configurar o entrypoint de build frontend para compilação e execução em testes.

**Definition of Done (DoD):**
- [x] `react` e `react-dom` fixados no `package.json`.
- [x] Build frontend e executor de testes rodam sem erros.

**Review Notes:**
- Verified: Dependências fixadas e build verificado.

---

### TASK-02 — Define `LoginRequest` and `AuthToken` Schemas

- **Task ID:** `TASK-02`
- **Layer:** `Model`
- **Depends On:** `None`
- **Status:** `verified`
- **Spec Reference:** `BR-01`

**Technical Design:**
Definir os tipos `LoginRequest` (`email`, `password`) e `AuthToken` (`token`, `expiresAt`) com schemas de validação para campos obrigatórios.

**Definition of Done (DoD):**
- [x] Schemas rejeitam `email` ou `password` vazios (`BR-01`).
- [x] Testes unitários cobrem parse válido e inválido.

**Review Notes:**
- Verified: Schemas aplicam `BR-01` corretamente.

---

### TASK-03 — Implement `authService.login()`

- **Task ID:** `TASK-03`
- **Layer:** `Service`
- **Depends On:** `TASK-02`
- **Status:** `verified`
- **Spec Reference:** `BR-02`, Section 4 (Non-Functional Requirements)

**Technical Design:**
Verificar credenciais no repositório de usuários usando comparação de hash em tempo constante e assinar um `AuthToken` com expiração. Retornar erro genérico de não autorizado em caso de falha sem logar segredos.

**Definition of Done (DoD):**
- [x] Credenciais válidas emitem `AuthToken` com expiração.
- [x] Credenciais inválidas retornam erro genérico sem revelar existência do e-mail (`BR-02`).
- [x] Nenhum campo de senha logado ou vazado em erros.

**Review Notes:**
- Verified: Comparação em tempo constante verificada; nenhum dado sensível logado.

---

### TASK-04 — Register `POST /login` Route

- **Task ID:** `TASK-04`
- **Layer:** `Controller`
- **Depends On:** `TASK-03`
- **Status:** `verified`
- **Spec Reference:** `Scenario 1`, `Scenario 2`

**Technical Design:**
Fazer parse de `LoginRequest`, invocar `authService.login()`, retornar `200 OK` com `AuthToken` no sucesso ou `401 Unauthorized` com `{ "error": "Invalid credentials" }` na falha.

**Definition of Done (DoD):**
- [x] `POST /login` retorna `200` com `AuthToken` para credenciais válidas (`Scenario 1`).
- [x] `POST /login` retorna `401` com erro genérico para credenciais inválidas (`Scenario 2`).

**Review Notes:**
- Verified: Handler fino delegando lógica de autenticação para `Service`.

---

### TASK-05 — Build React Login Form

- **Task ID:** `TASK-05`
- **Layer:** `UI/UX`
- **Depends On:** `TASK-01, TASK-04`
- **Status:** `verified`
- **Spec Reference:** `BR-01`, `BR-03`, `Scenario 3`

**Technical Design:**
Construir formulário React controlado com campos `email` e `password`, botão de envio desabilitado enquanto pendente e banner de erro inline no `401`. Armazenar o token emitido em memória de sessão do cliente e enviar via `Authorization: Bearer <token>`.

**Definition of Done (DoD):**
- [x] Campos vazios bloqueiam submissão (`BR-01`).
- [x] Botão de envio fica desabilitado enquanto requisição está em andamento (`BR-03`, `Scenario 3`).
- [x] Mensagem de erro genérica exibida no `401`.

**Review Notes:**
- Verified: Impede submissão duplicada; labels acessíveis e exibição de erro genérico verificados.

---

### TASK-06 — Add Login Integration & E2E Tests

- **Task ID:** `TASK-06`
- **Layer:** `Tests`
- **Depends On:** `TASK-05`
- **Status:** `verified`
- **Spec Reference:** `Scenario 1`, `Scenario 2`, `Scenario 3`

**Technical Design:**
Adicionar testes de integração da API para respostas `200` e `401`, além de testes de UI validando estado pendente e exibição de erro de forma isolada.

**Definition of Done (DoD):**
- [x] Todos os três cenários BDD cobertos por testes automatizados sem serviços externos.

**Review Notes:**
- Verified: Suíte determinística cobrindo todos os cenários de aceite.

---

## 5. Verification Plan

- **Prerequisites / Environment:** `None` *(servidor local iniciado na porta `8080` para o smoke check manual via `curl`; testes automatizados rodam de forma isolada)*

```bash
npm test
curl -i -X POST http://localhost:8080/login -H "Content-Type: application/json" -d '{"email":"user@example.com","password":"secret"}'
```

## 6. Verification

> Auditoria independente inspecionando código, camadas, testes e cenários BDD. Tasks mudam para `verified` na aprovação; a spec transiciona para `done` na aprovação (ou `rejected` na falha).

- [x] Todos os cenários BDD em `docs/examples/user-login-spec.md` passaram.
- [x] Nenhum comportamento não intencional ou violação da spec foi introduzido.
- [x] Plano de verificação executado e aprovado.
- [x] `CHANGELOG.md` e documentação relevante atualizados.
- **Auditor Notes:** Setup paralelo (`TASK-01`, `TASK-02`) e integração com múltiplas dependências na UI (`TASK-05`) concluídos; todas as restrições comportamentais, BDD e de segurança atendidas.
