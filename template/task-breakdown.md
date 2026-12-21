---
kind: template
description: Template para quebras técnicas de engenharia e rastreamento de subtasks (docs/tasks/[slug].md).
overridable: true
apply_when: on_task_creation
---

# Task Breakdown: [Título da Feature]

- **Slug:** `[slug]`
- **Spec:** `docs/specs/[slug].md`
- **Status:** `pending` | `working` | `implemented` | `rejected` | `verified`
- **Date:** `YYYY-MM-DD`
- **Owner:** `@username`

---

## 1. Visão Geral de Engenharia

Abordagem técnica autocontida, stack/dependências, estruturas de dados e limites arquiteturais que satisfazem a spec pai.

## 2. Layer Stack

```mermaid
block-beta
columns 1

ui["UI/UX — TASK-05: Componentes visuais e UX (Depends on: TASK-01, TASK-04)"]
controller["Controller — TASK-04: Pontos de entrada e roteamento (Depends on: TASK-03)"]
service["Service — TASK-03: Lógica de negócio e regras (Depends on: TASK-02)"]
repository["Repository — TASK-XX: Persistência e acesso a dados (Depends on: TASK-XX)"]
model["Model — TASK-02: Entidades e schemas (Depends on: None)"]
infra["Infra — TASK-01: Ambiente e dependências (Depends on: None)"]
tests["Tests — TASK-06: Verificação automatizada (Depends on: TASK-05)"]
docs["Docs — TASK-XX: Specs e registros arquiteturais (Depends on: None)"]
```

## 3. Implementation Flow

Ordem de execução derivada das declarações de `Depends On` das subtasks:

```mermaid
flowchart LR
    T1["TASK-01 (Infra)"] --> T5["TASK-05 (UI/UX)"]
    T2["TASK-02 (Model)"] --> T3["TASK-03 (Service)"]
    T3 --> T4["TASK-04 (Controller)"]
    T4 --> T5
    T5 --> T6["TASK-06 (Tests)"]
```

## 4. Subtasks

### TASK-01 — Título Curto da Subtask

- **Subtask ID:** `TASK-01`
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

### TASK-02 — Título Curto da Subtask

- **Subtask ID:** `TASK-02`
- **Layer:** `Infra` | `Model` | `Repository` | `Service` | `Controller` | `UI/UX` | `Tests` | `Docs`
- **Status:** `pending` | `working` | `implemented` | `rejected` | `verified`
- **Depends On:** `TASK-01`
- **Spec Reference:** `BR-02`, `Scenario 2` em `docs/specs/[slug].md`

**Technical Design:**
Design interno para esta subtask.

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

## 5. Plano de Verificação

Comandos, suítes de testes automatizados ou verificações manuais usados para validar a implementação frente à spec.

```bash
# Comandos de verificação
```

## 6. Verification

> Auditoria independente inspecionando código, camadas, testes e cenários BDD. Subtasks mudam para `verified` na aprovação; a spec transiciona para `done` na aprovação (ou `rejected` na falha).

- [ ] Todos os cenários BDD em `docs/specs/[slug].md` passaram.
- [ ] Nenhum comportamento não intencional ou violação da spec foi introduzido.
- [ ] Plano de verificação executado e aprovado.
- [ ] `CHANGELOG.md` e documentação relevante atualizados.
- **Auditor Notes:**
