---
kind: rules
description: Regras base de estrutura de documentação, nomenclatura semântica por slug, idioma e regras de spec/task.
overridable: true
apply_when: always
---

# Regras de Documentação e Manutenção

> [!IMPORTANT]
> Regras base do projeto. Edite este arquivo diretamente para adaptar as convenções ao repositório alvo.

## 1. Estrutura do Repositório

- `docs/`: Framework, fluxo, definições e regras ativas do projeto (`framework.md`, `workflow.md`, `definitions.md`, `rules.md`, `coding-style.md`, `versioning.md`).
- `docs/specs/`: Contratos de especificação de features (`[slug].md`).
- `docs/tasks/`: Quebras técnicas espelhando cada spec (`[slug].md`).
- `template/`: Templates de artefatos (`spec-contract.md`, `task-breakdown.md`).

## 2. Convenções de Idioma

- **Chaves Estruturais e Valores Enumerados:** Todas as chaves de metadados, nomes de campos e valores enumerados (`draft`, `pending`, `working`, `rejected`, `done`, `implemented`, `verified` e identificadores de `Layer`) **devem permanecer em inglês**.
- **Prosa e Descrições:** Valores de campos e conteúdo descritivo podem usar o idioma definido pelos mantenedores.

## 3. Regras de Spec Contract

1. **Contrato Obrigatório:** Toda nova feature ou mudança estrutural exige especificação em `docs/specs/` derivada de `template/spec-contract.md`.
2. **Nomenclatura Semântica por Slug:** Use nomes semânticos em `kebab-case` (`[slug].md`, ex.: `user-auth.md`, `payment-checkout.md`).
3. **Escopo de Domínio Único:** Cada spec deve cobrir um único domínio ou fronteira de feature coesa; declare dependências entre specs via `Depends On`.
4. **Resolução de Ambiguidades:** Resolva ambiguidades críticas de domínio, validação ou UX antes de mover uma spec para fora de `draft`.
5. **Identificadores Rastreáveis:** Numere regras de negócio (`BR-01`, `BR-02`, ...) e cenários BDD (`Scenario 1`, `Scenario 2`, ...) para que tasks, testes e revisões os referenciem sem ambiguidade.
6. **Ciclo de Vida do Status:** `draft` → `pending` → `working` → `done` (ou `rejected`).

## 4. Regras de Task Breakdown

1. **Espelhamento 1:1:** Toda quebra técnica deve corresponder exatamente ao slug da spec pai (`docs/specs/[slug].md` → `docs/tasks/[slug].md`).
2. **Contexto Autocontido:** Cada arquivo de task deve conter todo o contexto técnico, `Layer Stack`, `Implementation Flow` e critérios de `DoD` necessários para a implementação.
3. **Registros de Auditoria In-Place:** Registre resultados de revisão e notas de correção diretamente dentro de `docs/tasks/[slug].md`; não crie pastas separadas de relatórios de auditoria.
4. **Ciclo de Vida do Status:** `pending` → `working` → `implemented` → `verified` (ou `rejected`).

## 5. Regras de Manutenção

- Aplique o ciclo de entrega definido em [`framework.md`](framework.md) e [`workflow.md`](workflow.md).
- Siga as convenções de código em [`coding-style.md`](coding-style.md) e de release em [`versioning.md`](versioning.md).
- Mantenha contratos sincronizados com o código: mudanças comportamentais exigem atualização prévia da spec correspondente.
- Atualize `README.md` (e traduções, se presentes) sempre que uso, arquitetura ou dependências principais mudarem.
- Registre decisões arquiteturais relevantes na seção de decisões da spec ou em ADRs dedicados.
