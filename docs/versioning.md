---
kind: versioning
description: Convenções de Semantic Versioning, isolamento de branches, padrão de commit Chris Beams e Keep a Changelog.
overridable: true
apply_when: on_commit
---

# Convenções de Versionamento, Commits e Branching

> [!IMPORTANT]
> Padrões base de versionamento, commits e branching. Edite este arquivo conforme necessário para o repositório alvo.

## 1. Semantic Versioning (`MAJOR.MINOR.PATCH`)

- **`MAJOR`:** Mudanças incompatíveis (*breaking changes*) de API ou contrato.
- **`MINOR`:** Novas funcionalidades ou capacidades retrocompatíveis.
- **`PATCH`:** Correções de bugs ou atualizações de manutenção retrocompatíveis.
- **Pré-release (`0.x.y`):** Desenvolvimento inicial anterior à versão `1.0.0`.
- **Tags Git:** Formate tags de release como `vMAJOR.MINOR.PATCH` (ex.: `v0.1.0`).

## 2. Modelo de Branches

- **Branch Principal (`main`):** Mantida sempre limpa, estável e deployável.
- **Isolamento de Spec e Task (Slug 1:1):** Toda spec e sua task correspondente operam em branch dedicada correspondente ao slug da spec (ex.: `feat/[slug]`, `fix/[slug]` ou `[slug]`), criada a partir de `main`.
- **Documentação Flutuante:** Apenas `docs/` pode flutuar entre branches para ajustes transversais; código de implementação permanece estritamente isolado em sua branch até verificação e merge.

## 3. Padrão de Commits Atômicos (7 Regras de Chris Beams)

Todo commit deve representar uma única unidade lógica atômica e seguir as 7 regras:

1. **Separe o assunto do corpo com uma linha em branco** (mudanças triviais podem omitir o corpo).
2. **Limite a linha de assunto a 50 caracteres** (limite rígido absoluto de 72 caracteres).
3. **Capitalize a linha de assunto** (ex.: `Add login rate limiting`).
4. **Não termine a linha de assunto com ponto final.**
5. **Use o modo imperativo na linha de assunto** (deve completar: *"Se aplicado, este commit irá [assunto]"* / *"If applied, this commit will [subject]"*).
6. **Quebre as linhas do corpo em 72 caracteres.**
7. **Use o corpo para explicar *o quê* e *por quê*, e não *como*.**

### Rodapé de Rastreabilidade

Separe os rodapés do corpo com uma linha em branco e referencie a subtask resolvida e a spec:

```text
Add login credential validation service

Implement constant-time password verification and expiring session token
issuance without logging sensitive credentials.

Resolves: TASK-03
See also: docs/specs/user-login.md
```

## 4. Changelog (`CHANGELOG.md`)

Mantenha o `CHANGELOG.md` seguindo **Keep a Changelog**, extraindo o valor entregue e o resumo das regras diretamente de `docs/specs/[slug].md` ao concluir a feature:

```markdown
## [0.1.0] - YYYY-MM-DD

### Added
- Autenticação de usuário com sessões expirando (`user-login`: `BR-01`, `BR-02`).

### Changed / Fixed
- Ajustes comportamentais ou correções referenciando o slug da spec correspondente.
```
