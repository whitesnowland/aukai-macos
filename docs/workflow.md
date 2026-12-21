---
kind: workflow
description: Fluxograma do pipeline fixo de entrega em 4 etapas.
overridable: false
apply_when: always
---

# Fluxo de Entrega

Fluxograma do ciclo de vida definido em [`framework.md`](framework.md):

```mermaid
flowchart TD
    A["1. Contract (spec: draft)"] --> B{"Spec Pronta?"}
    B -- Não --> A
    B -- Sim --> C["2. Engineering (spec: pending -> working)"]
    C --> D["3. Implementation (task: working -> implemented)"]
    D --> E{"4. Verification (Independente)"}
    E -- "Subtask Falhou (task: rejected)" --> D
    E -- "Spec Falhou" --> F["spec: rejected"]
    F --> C
    E -- "Tudo Validado (tasks: verified)" --> G["spec: done"]
```
