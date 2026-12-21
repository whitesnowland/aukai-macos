---
kind: framework
version: 2.0.0
description: Pipeline principal de 4 etapas orientado a especificações, camadas arquiteturais e ciclos de vida de spec e plano.
overridable: false
apply_when: always
---

# Stoat Framework

## 1. Pipeline de Entrega

Toda feature ou mudança estrutural percorre um **pipeline fixo de 4 etapas**:

1. **Contract (`docs/specs/[slug].md`)**
   - Especifica *o quê* deve ser entregue e *por quê*: escopo (`In Scope` / `Out of Scope`), regras de negócio numeradas (`BR-01`, `BR-02`, ...), restrições não-funcionais, cenários de aceite BDD numerados (`Given / When / Then`) e dependências de specs anteriores (`Depends On`).
2. **Engineering (`docs/plans/[slug].md`)**
   - Espelha exatamente o `[slug]` semântico da spec pai (`1:1`) e permanece autocontido.
   - Decompõe o contrato em **tasks** técnicas atômicas (`TASK-01`, `TASK-02`, ...), definindo **Layer** arquitetural, `Layer Stack`, `Implementation Flow`, `Spec Reference` (`BR-xx`, `Scenario X`), `Definition of Done (DoD)` e design interno.
3. **Implementation**
   - Executa tasks atômicas (incluindo testes automatizados) em uma feature branch isolada em conformidade com `coding-style.md`, `rules.md` e a spec pai.
   - Move cada task de `working` para `implemented` quando o código e as verificações locais estiverem concluídos.
4. **Verification**
   - Auditoria independente (**Princípio dos Quatro Olhos**: quem implementa uma spec ou task não pode ser o revisor) inspecionando qualidade de código, camadas arquiteturais, aderência ao estilo, execução dos testes (`Verification Plan`), cenários BDD e `CHANGELOG.md`.
   - Tasks validadas transicionam de `implemented` para `verified`; tasks reprovadas transicionam para `rejected` com `Review Notes` estruturadas (`Violation`, `Expected Behavior`, `Failing Tests`, `Files to Fix`) antes de retornar para `working`.
   - Uma spec transiciona para `done` **somente** ao passar nesta etapa; caso contrário, transiciona para `rejected`.

## 2. Artefatos

| Artefato | Template | Exemplo de Referência | Propósito |
| :--- | :--- | :--- | :--- |
| `docs/specs/[slug].md` | [`spec-contract.md`](../templates/spec-contract.md) | [`user-login-spec.md`](../examples/user-login-spec.md) | Especificação comportamental, regras de negócio e critérios BDD |
| `docs/plans/[slug].md` | [`implementation-plan.md`](../templates/implementation-plan.md) | [`user-login-plan.md`](../examples/user-login-plan.md) | Decomposição atômica em tasks, pilha de camadas, fluxo de implementação e rastreamento |

## 3. Camadas Padrão (`Layer`)

Toda task deve declarar uma `Layer` arquitetural:

- `Infra`: Contêineres, ambientes, dependências, CI/CD e configuração de runtime
- `Model`: Estruturas de dados, entidades, schemas e contratos de domínio
- `Repository`: Persistência, acesso a armazenamento e dados externos
- `Service`: Lógica de negócio, regras de domínio e orquestração
- `Controller`: Pontos de entrada, tratamento de requisições/comandos e roteamento CLI/API
- `UI/UX`: Interface de usuário, componentes visuais e fluxo de interação
- `Tests`: Verificação automatizada unitária, de integração, E2E e aceitação
- `Docs`: Especificações, READMEs, guias operacionais e registros arquiteturais

## 4. Ciclo de Vida

### Ciclo de Vida da Spec (`docs/specs/[slug].md`)

- **`draft`:** Especificação em refinamento; escopo, regras de negócio (`BR-xx`) e cenários BDD ainda em definição.
- **`pending`:** Contrato fechado e pronto para o plano de implementação (`docs/plans/[slug].md`).
- **`working`:** Engenharia e execução de tasks ativas na feature branch dedicada. Qualquer mudança comportamental descoberta durante o trabalho deve atualizar a spec antes de prosseguir.
- **`rejected`:** Spec rejeitada na revisão ou reprovada em `Verification`; requer ajuste antes de retornar ao fluxo.
- **`done`:** Atribuído **somente** após aprovação em `Verification`.

### Ciclo de Vida do Plano e das Tasks (`docs/plans/[slug].md`)

Aplica-se tanto ao plano de implementação geral quanto a cada task individual (`TASK-XX`):

- **`pending`:** Plano ou task definido e aguardando início.
- **`working`:** Implementação em andamento (persiste durante commits intermediários/WIP na branch).
- **`implemented`:** Código/testes concluídos com verificações locais passando; desbloqueia tasks dependentes listadas via `Depends On`.
- **`rejected`:** Reprovada em `Verification`; exige `Review Notes` estruturadas antes de retornar para `working`.
- **`verified`:** Verificada de forma independente em `Verification` contra `DoD`, testes automatizados e regras da spec (**Princípio dos Quatro Olhos**).

## 5. Documentos Relacionados

- **Fluxograma de Entrega:** [`workflow.md`](workflow.md)
- **Definições e Orquestração:** [`definitions.md`](definitions.md)
- **Configuração de Projeto:** [`rules.md`](../rules.md) · [`coding-style.md`](../coding-style.md) · [`versioning.md`](../versioning.md)
