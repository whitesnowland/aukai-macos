---
kind: template
description: Template para planos de implementação de engenharia e rastreamento de tasks (docs/plans/[slug].md).
overridable: true
apply_when: on_plan_creation
---

# Implementation Plan: [Feature Title]

- **Slug:** `[slug]`
- **Spec:** `docs/specs/[slug].md`
- **Status:** `pending` | `working` | `implemented` | `rejected` | `verified`
- **Date:** `YYYY-MM-DD`
- **Owner:** `@username`

---

## 1. Engineering Overview

Abordagem técnica autocontida, stack/dependências, estruturas de dados e limites arquiteturais que satisfazem a spec pai.

## 2. Layer Stack

| Layer | Tasks | Responsibility | Depends On |
| :--- | :--- | :--- | :--- |
| `UI/UX` | `TASK-05` | Componentes visuais e UX | `TASK-01, TASK-04` |
| `Controller` | `TASK-04` | Pontos de entrada e roteamento | `TASK-03` |
| `Service` | `TASK-03` | Lógica de negócio e regras | `TASK-02` |
| `Repository` | `TASK-XX` | Persistência e acesso a dados | `TASK-XX` |
| `Model` | `TASK-02` | Entidades e schemas | `None` |
| `Infra` | `TASK-01` | Ambiente e dependências | `None` |
| `Tests` | `TASK-06` | Verificação automatizada | `TASK-05` |
| `Docs` | `TASK-XX` | Specs e registros arquiteturais | `None` |

## 3. Implementation Flow

Ordem de execução derivada das declarações de `Depends On` das tasks:

```mermaid
flowchart LR
    T1["TASK-01 (Infra)"] --> T5["TASK-05 (UI/UX)"]
    T2["TASK-02 (Model)"] --> T3["TASK-03 (Service)"]
    T3 --> T4["TASK-04 (Controller)"]
    T4 --> T5
    T5 --> T6["TASK-06 (Tests)"]
```

## 4. Tasks

### TASK-01 — Short Task Title

- **Task ID:** `TASK-01`
- **Layer:** `Infra` | `Model` | `Repository` | `Service` | `Controller` | `UI/UX` | `Tests` | `Docs`
- **Status:** `pending` | `working` | `implemented` | `rejected` | `verified`
- **Depends On:** `None` | `TASK-XX`
- **Spec Reference:** `BR-01`, `Scenario 1` em `docs/specs/[slug].md`

**Technical Design:**
Design interno, componentes, fluxo de dados e casos de borda.

**Definition of Done (DoD):**
- [ ] Critério objetivo e testável de conclusão cobrindo as regras referenciadas (`BR-xx`).

**Review Notes:**
- *(Vazio até ser revisado. Se `rejected`, utilize o formato estruturado abaixo.)*

---

### TASK-02 — Short Task Title

- **Task ID:** `TASK-02`
- **Layer:** `Infra` | `Model` | `Repository` | `Service` | `Controller` | `UI/UX` | `Tests` | `Docs`
- **Status:** `pending` | `working` | `implemented` | `rejected` | `verified`
- **Depends On:** `TASK-01`
- **Spec Reference:** `BR-02`, `Scenario 2` em `docs/specs/[slug].md`

**Technical Design:**
Design interno para esta task.

**Definition of Done (DoD):**
- [ ] Critério objetivo e testável de conclusão.

**Review Notes:**
```markdown
<!-- Formato estruturado quando Status for rejected:
- **Violation:** [Regra de negócio (BR-xx) violada ou teste falhando]
- **Expected Behavior:** [Comportamento esperado conforme a spec]
- **Failing Tests:** `caminho/do/teste_falhando`
- **Files to Fix:** `caminho/do/arquivo`
-->
```

---

## 5. Verification Plan

Comandos, suítes de testes automatizados ou verificações manuais usados para validar a implementação frente à spec. Pré-requisitos globais do repositório ficam no `README.md` / `docs/rules.md` e não devem ser repetidos aqui.

- **Prerequisites / Environment:** `None` *(ou variáveis de ambiente, serviços, flags e setup específicos desta feature necessários para reproduzir a verificação de forma independente)*

```bash
# Comandos de verificação
```

## 6. Verification

> Auditoria independente inspecionando código, camadas, testes e cenários BDD. Tasks mudam para `verified` na aprovação; a spec transiciona para `done` na aprovação (ou `rejected` na falha).

- [ ] Todos os cenários BDD em `docs/specs/[slug].md` passaram.
- [ ] Nenhum comportamento não intencional ou violação da spec foi introduzido.
- [ ] Plano de verificação executado e aprovado.
- [ ] `CHANGELOG.md` e documentação relevante atualizados.
- **Auditor Notes:**
