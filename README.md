# Aukai macOS (`Aukai.app`)

> [!WARNING]
> **Em Construção:** Este repositório está em transição para a arquitetura multi-repo do ecossistema Aukai e receberá evoluções futuras (como descoberta de runtime local ou via Tailscale e nova interface de conversa). A base atual corresponde ao aplicativo `v1.0.0` (terminal PTY nativo em Swift + SwiftUI + SwiftTerm).

Cliente nativo para **macOS 13+** (Apple Silicon e Intel) do assistente pessoal **Aukai**, desenvolvido em **Swift + SwiftUI + SwiftTerm**.

> Este repositório faz parte do ecossistema **[Aukai](https://github.com/whitesnowland/aukai)**. Consulte a documentação geral na [Wiki do Aukai](https://github.com/whitesnowland/aukai/tree/main/wiki) — especialmente [Interfaces Clientes](https://github.com/whitesnowland/aukai/blob/main/wiki/interfaces.md).

---

## Visão de Funcionamento

O objetivo do `Aukai.app` é oferecer uma experiência simples ao usuário final: abrir o aplicativo e conversar com o assistente, sem precisar gerenciar containers manualmente:
- **Conexão com runtime:** localizar um [`aukai-runtime`](https://github.com/whitesnowland/aukai-runtime) disponível (na própria máquina ou na rede privada via Tailscale) e, caso nenhum runtime esteja rodando, provisionar/montar automaticamente o runtime local.
- **Base atual (`v1.0.0`):** janela nativa com terminal PTY dedicado (`SwiftTerm`) conectado ao container do assistente, com detecção de runtime Docker (Colima, OrbStack, Docker Desktop), instalação automática de Colima via Homebrew quando necessário, detecção de login `agy` sem interceptação de tokens e encerramento limpo da sessão.

---

## O que este repositório contém

```text
aukai-macos/
├── AukaiApp/                # Pacote SwiftPM (macOS 13+)
│   ├── Package.swift
│   ├── Sources/AukaiCore/   # Detecção de runtime, Colima/Docker, build, login e cleanup
│   ├── Sources/AukaiApp/    # Interface SwiftUI e terminal PTY dedicado (SwiftTerm)
│   └── Tests/AukaiCoreTests/# Testes unitários Swift Testing
├── build-macos-app.sh       # Script de empacotamento standalone do Aukai.app
├── tests/
│   └── verify-macos-app.sh  # Suíte de verificação de build, testes e bundle
└── docs/                    # Stoat Framework v2.0.0 (guides/, templates/, specs/, plans/)
```

---

## Governança e Desenvolvimento

Novas features seguem o **Stoat Framework `v2.0.0`** documentado em [`docs/guides/framework.md`](docs/guides/framework.md) e [`docs/guides/workflow.md`](docs/guides/workflow.md):
- **Especificações:** [`docs/specs/`](docs/specs/)
- **Planos de implementação:** [`docs/plans/`](docs/plans/)
- **Versionamento e commits:** [`docs/versioning.md`](docs/versioning.md)
