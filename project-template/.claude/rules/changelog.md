---
paths:
  - "CHANGELOG.md"
  - "package.json"
  - "pom.xml"
---

# Regras de Changelog e Versionamento

## Padrões adotados
- **CHANGELOG**: [Keep a Changelog v1.1.0](https://keepachangelog.com/pt-BR/1.1.0/)
- **Versionamento**: [SemVer 2.0.0](https://semver.org/lang/pt-BR/)

## SemVer: quando incrementar
| Mudança | Versão | Exemplo |
|---|---|---|
| Bug fix compatível | PATCH | 1.2.3 → 1.2.4 |
| Feature nova compatível | MINOR | 1.2.3 → 1.3.0 |
| Breaking change | MAJOR | 1.2.3 → 2.0.0 |

**Antes de 1.0.0** (`0.x.y`): a API é considerada instável; MINOR pode quebrar.

## Estrutura do CHANGELOG
```markdown
# Changelog

Todas as mudanças notáveis deste projeto serão documentadas neste arquivo.

O formato é baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/),
e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Unreleased]

### Added
- [descrição]

### Fixed
- [descrição]

## [1.2.0] - 2026-05-17

### Added
- Endpoint `/api/v1/users/me` para retornar dados do usuário logado

### Changed
- Migração de Express pra Fastify (ganho de ~30% em throughput)

### Fixed
- Race condition no pool de conexões TypeORM em alta concorrência

## [1.1.0] - 2026-04-12
...
```

## Seções do Keep a Changelog
| Seção | Quando usar |
|---|---|
| **Added** | Feature/endpoint/funcionalidade nova |
| **Changed** | Mudança em funcionalidade existente |
| **Deprecated** | Aviso de remoção futura (ainda funciona) |
| **Removed** | Feature removida nessa versão |
| **Fixed** | Correção de bug |
| **Security** | Correção de vulnerabilidade |

## Regras de manutenção
- **Toda mudança relevante** entra na seção `[Unreleased]` no topo
- Mudanças irrelevantes (typo, formatação de comentário, refactor sem impacto): **não** vão no CHANGELOG
- Ao liberar versão:
  1. Renomear `[Unreleased]` para `[X.Y.Z] - YYYY-MM-DD` (data ISO)
  2. Criar nova `[Unreleased]` vazia no topo
  3. Atualizar `version` no `package.json` / `pom.xml`
  4. Criar tag git: `git tag -a vX.Y.Z -m "Release X.Y.Z"`
  5. Push: `git push origin vX.Y.Z`

## Ao gerar código que afeta o usuário
**Sempre** sugerir entrada no CHANGELOG. Ex.:
> "Apliquei a mudança. Sugiro adicionar ao CHANGELOG `[Unreleased]`:
> ### Added
> - Endpoint `/api/v1/health` para monitoramento de saúde"

## Não confundir com commits
- **Commit message**: descreve a mudança técnica ("Adiciona endpoint health")
- **CHANGELOG entry**: descreve o impacto pro usuário ("Endpoint de health check disponível em `/api/v1/health`")
- Vários commits podem virar uma única entrada no CHANGELOG
