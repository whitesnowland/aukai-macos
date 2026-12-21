---
kind: template
description: Template para contratos de especificação de features (docs/specs/[slug].md).
overridable: true
apply_when: on_spec_creation
---

# [Feature Title]

- **Slug:** `[slug]`
- **Status:** `draft` | `pending` | `working` | `rejected` | `done`
- **Depends On:** `None` | `docs/specs/[dependency-slug].md` | `<org>/<repo>:docs/specs/[dependency-slug].md` *(opcional `@v1.0.0`; separados por vírgula)*
- **Date:** `YYYY-MM-DD`
- **Owner:** `@username`

---

## 1. Context and Objective

Definição do problema e resultado esperado de negócio ou sistema.

## 2. Scope

### In Scope
- Item 1
- Item 2

### Out of Scope (Non-Goals)
- Item fora de escopo 1

## 3. Business Rules and Edge Cases

Defina regras numeradas e comportamento de casos de borda sem prescrever detalhes de implementação.

- **`[BR-01]` Validação:** Formato, campos obrigatórios e limites.
- **`[BR-02]` Segurança e Permissões:** Controle de acesso, privacidade e limites de uso.
- **`[BR-03]` Tratamento de Falhas:** Comportamento esperado sob entrada inválida, timeout ou indisponibilidade.

## 4. Non-Functional Requirements and Constraints

- Restrições de segurança, privacidade, performance, disponibilidade ou compatibilidade.

## 5. Acceptance Criteria (BDD / Gherkin)

- **Scenario 1 (Happy Path):**
  - **Given** [pré-condição inicial]
  - **When** [ação ou evento disparado]
  - **Then** [resultado esperado observável]
- **Scenario 2 (Error Handling):**
  - **Given** [estado inválido ou pré-condição de falha]
  - **When** [ação ou evento disparado]
  - **Then** [comportamento de erro esperado]

## 6. Decisions and References

- Specs relacionadas, issues, PRs ou decisões de produto/domínio registradas durante o refinamento.
