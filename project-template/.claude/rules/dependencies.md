---
paths:
  - "package.json"
  - "pnpm-lock.yaml"
  - "package-lock.json"
  - "yarn.lock"
  - "pom.xml"
  - "build.gradle*"
  - "renovate.json"
  - ".github/dependabot.yml"
---

# Política de Dependências

## Ferramenta de monitoramento
- **Renovate** é a preferida (funciona em GitLab, que é o principal)
- **Dependabot** apenas pra repos no GitHub.com

## Política por tipo de update
| Tipo | Versão | Ação |
|---|---|---|
| **Patch** | 1.2.3 → 1.2.4 | Auto-merge se CI verde |
| **Minor** | 1.2.x → 1.3.x | MR pra revisar, sem urgência |
| **Major** | 1.x → 2.x | MR com label `breaking-change`, revisão manual |
| **Security** | qualquer | MR imediato, prioridade alta, revisar em 24h |

## Configuração Renovate (`./renovate.json`)
Template inicial:
```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended"],
  "timezone": "America/Sao_Paulo",
  "schedule": ["every monday before 9am"],
  "labels": ["dependencies"],
  "packageRules": [
    {
      "matchUpdateTypes": ["patch"],
      "automerge": true,
      "automergeType": "branch"
    },
    {
      "matchUpdateTypes": ["minor"],
      "automerge": false
    },
    {
      "matchUpdateTypes": ["major"],
      "labels": ["dependencies", "breaking-change"],
      "automerge": false
    }
  ],
  "vulnerabilityAlerts": {
    "enabled": true,
    "labels": ["security"],
    "automerge": false
  },
  "prConcurrentLimit": 5,
  "prHourlyLimit": 2
}
```

## Pin de versões
- **Aplicações**: pinar versões exatas no `package.json` (sem `^` ou `~`)
- **Bibliotecas publicadas**: usar ranges (`^` para minor, `~` para patch)
- **Sempre** commitar o lockfile (`pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`)

## Antes de adicionar uma dependência nova
**Sempre** perguntar:
1. Existe alternativa nativa da plataforma?
2. A biblioteca é mantida? (último commit < 6 meses)
3. Tem testes? Documentação?
4. Quantas dependências transitivas ela traz?
5. Tem vulnerabilidades conhecidas? (`npm audit [pacote]`)
6. Licença é compatível? (MIT, Apache 2.0 ok; GPL exige análise)

## Auditoria de segurança
- Em todo CI: `npm audit --audit-level=high` (ou `pnpm audit`, `mvn dependency-check`)
- Vulnerabilidades **High/Critical**: **bloquear** build
- Rodar manualmente antes de cada release: `npm audit`

## Atualizações de major version
- **Nunca** misturar com features no mesmo MR
- Sempre em MR separado, com:
  - Link pro CHANGELOG da biblioteca atualizada
  - Lista de breaking changes identificadas
  - Quais arquivos foram ajustados
  - Resultado completo de `npm test` antes/depois

## Lockfile conflicts
- Em merge conflicts no lockfile: **nunca** editar manualmente
- Deletar e rodar `pnpm install` (ou equivalente) pra regenerar
- Verificar que `package.json` está correto antes de reinstalar
