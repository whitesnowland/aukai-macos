---
kind: rules
description: Regras base de estrutura de documentação, nomenclatura semântica por slug, idioma e regras de spec/plan.
overridable: true
apply_when: always
---

# Documentation & Maintenance Rules

> [!IMPORTANT]
> Regras base do projeto. Edite este arquivo diretamente para adaptar as convenções ao repositório alvo.

## 1. Repository Layout

- `docs/`: Regras ativas do projeto (`rules.md`, `coding-style.md`, `versioning.md`).
- `docs/guides/`: Núcleo imutável do framework (`framework.md`, `workflow.md`, `definitions.md`).
- `docs/templates/`: Templates de artefatos (`spec-contract.md`, `implementation-plan.md`).
- `docs/examples/`: Exemplos de referência (`user-login-spec.md`, `user-login-plan.md`).
- `docs/specs/`: Contratos de especificação de features (`[slug].md`).
- `docs/plans/`: Planos de implementação espelhando cada spec (`[slug].md`).

## 2. Language Conventions

- **Structural Keys & Enumerated Values:** Nos arquivos de configuração do projeto (`rules.md`, `coding-style.md`, `versioning.md`) e em todos os arquivos de artefato (`docs/specs/`, `docs/plans/`, `docs/templates/`, `docs/examples/`), todas as chaves estruturais — incluindo todos os títulos e subtítulos (`#`, `##`, `###`), cabeçalhos de tabela, chaves de metadados, nomes de campos e valores de propriedades enumeradas ou tipadas (`draft`, `pending`, `working`, `rejected`, `done`, `implemented`, `verified`, `None` e identificadores de `Layer`) — **devem permanecer em inglês**.
- **Prosa e Descrições:** Valores descritivos de campos e prosa do corpo podem usar o idioma definido pelos mantenedores.

## 3. Spec Contract Rules

1. **Contrato Obrigatório e Linha de Corte:**
   - **Exigem Spec e Implementation Plan:** Qualquer nova feature, mudança de comportamento observável, novo contrato/interface ou mudança arquitetural/estrutural exige especificação em `docs/specs/` derivada de `docs/templates/spec-contract.md`.
   - **Dispensam Spec e Implementation Plan:** Typos, ajustes puramente documentais sem mudança de contrato, manutenção de dependências sem breaking changes e hotfixes pontuais sem alteração comportamental (seguindo apenas `coding-style.md` e `versioning.md`).
2. **Nomenclatura Semântica por Slug:** Use nomes semânticos em `kebab-case` (`[slug].md`, ex.: `user-auth.md`, `payment-checkout.md`).
3. **Escopo de Domínio Único e Dependências (`Depends On`):** Cada spec deve cobrir um único domínio ou fronteira de feature coesa. Declare dependências separadas por vírgula via `Depends On` usando caminho local (`docs/specs/[dependency-slug].md`) ou referência cross-repo (`<org>/<repo>:docs/specs/[dependency-slug].md`, opcionalmente com tag/versão como `<org>/<repo>@v1.0.0:docs/specs/[dependency-slug].md`). Dependências cross-repo exigem que o contrato referenciado já esteja fechado/estável antes do início da implementação dependente.
4. **Resolução de Ambiguidades:** Resolva ambiguidades críticas de domínio, validação ou UX antes de mover uma spec para fora de `draft`.
5. **Identificadores Rastreáveis:** Numere regras de negócio (`BR-01`, `BR-02`, ...) e cenários BDD (`Scenario 1`, `Scenario 2`, ...) para que tasks, testes e revisões os referenciem sem ambiguidade.
6. **Ciclo de Vida do Status:** `draft` → `pending` → `working` → `done` (ou `rejected`).

## 4. Implementation Plan Rules

1. **Espelhamento 1:1:** Todo plano de implementação deve corresponder exatamente ao slug da spec pai (`docs/specs/[slug].md` → `docs/plans/[slug].md`).
2. **Contexto Autocontido:** Cada plano de implementação deve conter todo o contexto técnico, `Layer Stack`, `Implementation Flow` e critérios de `DoD` necessários para a implementação.
3. **Registros de Auditoria In-Place:** Registre resultados de revisão e notas de correção diretamente dentro de `docs/plans/[slug].md`; não crie pastas separadas de relatórios de auditoria.
4. **Ciclo de Vida do Status:** `pending` → `working` → `implemented` → `verified` (ou `rejected`).

## 5. Maintenance Rules

- Aplique o ciclo de entrega definido em [`framework.md`](guides/framework.md) e [`workflow.md`](guides/workflow.md).
- Siga as convenções de código em [`coding-style.md`](coding-style.md) e de release em [`versioning.md`](versioning.md).
- Mantenha contratos sincronizados com o código: mudanças comportamentais exigem atualização prévia da spec correspondente.
- Atualize `README.md` (e traduções, se presentes) sempre que uso, arquitetura ou dependências principais mudarem.
- Registre decisões arquiteturais relevantes na seção de decisões da spec ou em ADRs dedicados.
