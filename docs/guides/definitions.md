---
kind: definitions
description: Glossário técnico e regras operacionais para status, camadas, dependências, segregação de papéis e orquestração de execução.
overridable: false
apply_when: on_demand
---

# Definições e Guia de Uso

Definições normativas de status, campos de metadados e orquestração de dependências referenciados em [`framework.md`](framework.md).

---

## 1. Status da Spec (`docs/specs/[slug].md`)

- **`draft`:** Especificação inicial em refinamento; escopo, regras de negócio e critérios BDD ainda não finalizados.
- **`pending`:** Contrato comportamental fechado; pronto para o plano de implementação (`docs/plans/[slug].md`).
- **`working`:** Engenharia e implementação de tasks ativas.
- **`rejected`:** Spec rejeitada na revisão ou reprovada em `Verification`; requer remediação.
- **`done`:** Aprovada em `Verification`.

### Formatos de `Depends On` na Spec

- **Dependência local (mesmo repositório):** `docs/specs/[dependency-slug].md`
- **Dependência cross-repo (outro repositório):** `<org>/<repo>:docs/specs/[dependency-slug].md` *(opcionalmente com referência de tag/versão, ex.: `<org>/<repo>@v1.0.0:docs/specs/[dependency-slug].md`)*
- Múltiplas dependências são separadas por vírgula. Dependências cross-repo exigem que o contrato referenciado já esteja fechado/estável antes do início da implementação dependente.

---

## 2. Status do Plano e das Tasks (`docs/plans/[slug].md`)

- **`pending`:** Plano ou task definido; execução ainda não iniciada.
- **`working`:** Desenvolvimento ativo, incluindo commits intermediários/WIP.
- **`implemented`:** Implementação concluída com verificações locais passando; desbloqueia tasks dependentes.
- **`rejected`:** Reprovada em `Verification`; exige `Review Notes` estruturadas antes de retornar para `working`.
- **`verified`:** Verificada de forma independente contra `DoD`, testes automatizados e critérios de aceite da spec.

---

## 3. Campos da Task

- **`Task ID`:** Identificador sequencial `TASK-XX` dentro do plano de implementação (ex.: `TASK-01`, `TASK-02`), referenciado nos rodapés de commit (`Resolves: TASK-XX`).
- **`Layer`:** Responsabilidade arquitetural (`Infra`, `Model`, `Repository`, `Service`, `Controller`, `UI/UX`, `Tests`, `Docs`).
- **`Status`:** `pending` | `working` | `implemented` | `rejected` | `verified`.
- **`Depends On`:** `None` ou IDs de tasks anteriores separados por vírgula (`TASK-01, TASK-04`) que precisam atingir `implemented` antes do início da execução.
- **`Spec Reference`:** Rastreabilidade explícita para regras de negócio numeradas (`BR-01`) e cenários BDD (`Scenario 1`) em `docs/specs/[slug].md`.
- **`Definition of Done (DoD)`:** Checklist binário e verificável de critérios de conclusão da task.

---

## 4. Regras de Execução e Orquestração

1. **Execução Paralela:** Tasks com `Depends On: None` (ou com todas as dependências anteriores em `implemented` ou `verified`) podem ser executadas de forma concorrente por múltiplos contribuidores ou workers paralelos.
2. **Segregação de Papéis (Princípio dos Quatro Olhos):** Quem implementa uma spec ou task não pode ser o revisor.
3. **Remediação com Contexto Zerado:** Ao marcar uma task como `rejected`, `Review Notes` deve registrar explicitamente `Violation`, `Expected Behavior`, `Failing Tests` e `Files to Fix` para que qualquer contribuidor sem contexto prévio corrija diretamente.
4. **Auditoria de Verificação:** Uma spec transiciona para `done` somente após aprovação em `Verification`.

> **Exemplo de Referência:** [`user-login-plan.md`](../examples/user-login-plan.md) (`TASK-01` `Infra` e `TASK-02` `Model` executam em paralelo com `Depends On: None`; `TASK-05` `UI/UX` bloqueia em `TASK-01, TASK-04`).
