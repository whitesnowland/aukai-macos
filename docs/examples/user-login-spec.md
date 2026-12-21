# User Login

- **Slug:** `user-login`
- **Status:** `done`
- **Depends On:** `None`
- **Date:** `2026-12-14`
- **Owner:** `@maintainer`

---

## 1. Context and Objective

Usuários necessitam de uma sessão autenticada para acessar áreas protegidas da aplicação. Esta feature estabelece a autenticação por credenciais e a interação de login para o usuário.

## 2. Scope

### In Scope
- Autenticação utilizando credenciais de e-mail e senha.
- Emissão de sessão autenticada com expiração mediante credenciais válidas.
- Interface de login com campos de credenciais, estado de envio pendente e feedback de erro de autenticação.

### Out of Scope (Non-Goals)
- Fluxo de redefinição / recuperação de senha.
- Provedores de identidade de terceiros / OAuth.
- Autenticação multifator (MFA).

## 3. Business Rules and Edge Cases

- **`[BR-01]` Credenciais Obrigatórias:** Tanto e-mail quanto senha devem ser não vazios antes de tentar autenticar.
- **`[BR-02]` Resposta Genérica de Falha:** Credenciais inválidas devem retornar erro genérico de autenticação sem revelar se o e-mail informado está cadastrado.
- **`[BR-03]` Submissão Única em Andamento:** Submissões concorrentes de login devem ser bloqueadas enquanto uma requisição de autenticação está pendente.

## 4. Non-Functional Requirements and Constraints

- Senhas nunca devem ser registradas em logs, ecoadas ou expostas em respostas ou diagnósticos do cliente.
- A latência de resposta da autenticação deve permanecer abaixo de 300 ms sob carga nominal.
- Credenciais de sessão devem permanecer restritas à sessão ativa do cliente sem persistir senhas em texto puro.

## 5. Acceptance Criteria (BDD / Gherkin)

- **Scenario 1 (Happy Path):**
  - **Given** uma conta de usuário ativa existe com credenciais válidas
  - **When** o usuário submete e-mail e senha correspondentes
  - **Then** uma sessão autenticada com timestamp de expiração é emitida e o acesso é concedido
- **Scenario 2 (Invalid Credentials):**
  - **Given** um usuário submete e-mail não cadastrado ou senha incorreta
  - **When** a autenticação é avaliada
  - **Then** o acesso é rejeitado com erro genérico de autenticação sem revelar existência da conta
- **Scenario 3 (Pending Submission State):**
  - **Given** uma requisição de autenticação está em andamento
  - **When** o usuário tenta submeter novamente
  - **Then** submissões duplicadas são bloqueadas até a conclusão da requisição ativa

## 6. Decisions and References

- Plano de implementação pareado: [`user-login-plan.md`](user-login-plan.md).
