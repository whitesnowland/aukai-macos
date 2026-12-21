---
kind: template
description: Template para contratos de especificação de features (docs/specs/[slug].md).
overridable: true
apply_when: on_spec_creation
---

# [Título da Feature]

- **Slug:** `[slug]`
- **Status:** `draft` | `pending` | `working` | `rejected` | `done`
- **Depends On:** `None` | `docs/specs/[dependency-slug].md`
- **Date:** `YYYY-MM-DD`
- **Owner:** `@username`

---

## 1. Contexto e Objetivo

Definição do problema e resultado esperado de negócio ou sistema.

## 2. Escopo

### In Scope
- Item 1
- Item 2

### Out of Scope (Non-Goals)
- Item fora de escopo 1

## 3. Regras de Negócio e Casos de Borda

Defina regras numeradas e comportamento de casos de borda sem prescrever detalhes de implementação.

- **`[BR-01]` Validação:** Formato, campos obrigatórios e limites.
- **`[BR-02]` Segurança e Permissões:** Controle de acesso, privacidade e limites de uso.
- **`[BR-03]` Tratamento de Falhas:** Comportamento esperado sob entrada inválida, timeout ou indisponibilidade.

## 4. Requisitos Não-Funcionais e Restrições

- Restrições de segurança, privacidade, performance, disponibilidade ou compatibilidade.

## 5. Critérios de Aceite (BDD / Gherkin)

- **Scenario 1 (Happy Path):**
  - **Given** [pré-condição inicial]
  - **When** [ação ou evento disparado]
  - **Then** [resultado esperado observável]
- **Scenario 2 (Error Handling):**
  - **Given** [estado inválido ou pré-condição de falha]
  - **When** [ação ou evento disparado]
  - **Then** [comportamento de erro esperado]

## 6. Decisões e Referências

- Specs relacionadas, issues, PRs ou decisões de produto/domínio registradas durante o refinamento.
