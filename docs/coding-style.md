---
kind: coding-style
description: Padrões agnósticos de linguagem para formatação, indentação e estrutura de código.
overridable: true
apply_when: on_code_change
---

# Guia de Estilo de Código

> [!IMPORTANT]
> Padrões base agnósticos de linguagem. Edite este arquivo conforme a stack do projeto; ferramentas automatizadas (`.editorconfig`, linters, formatters) têm precedência.

## 1. Formatação de Arquivo

- **Codificação:** `UTF-8` sem BOM.
- **Quebras de Linha:** Unix (`LF` / `\n`); nunca `CRLF` (`\r\n`).
- **Nova Linha Final:** Encerre todo arquivo com uma única quebra de linha.
- **Espaços no Fim da Linha:** Remova espaços e tabs excedentes, salvo exigência sintática.

## 2. Indentação

- **Espaços sobre Tabs:** Utilize espaços por padrão.
- **Largura da Indentação:** **2 espaços** por nível por padrão.
- **Exceções de Linguagem:** Respeite padrões estritos de linguagem ou formato (ex.: 4 espaços em Python/PEP 8, tabs em `Makefile` e Go/`gofmt`).

## 3. Estrutura e Legibilidade de Código

- **Comprimento de Linha:** Alvo de 80–100 caracteres, salvo override por formatter da linguagem.
- **Modularidade:** Prefira funções pequenas e coesas, com aninhamento raso e *early returns*.
- **Nomenclatura:** Utilize identificadores claros e idiomáticos na linguagem alvo.
- **Comentários e Docstrings:** Documente *por quê* decisões não óbvias existem em vez de repetir *o quê* o código faz; mantenha docstrings sincronizadas com o comportamento.
- **Deduplicação:** Extraia helpers compartilhados em vez de duplicar lógica não trivial.
