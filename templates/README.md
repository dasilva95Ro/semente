# [NOME_DO_PROJETO]

> [DESCRICAO_CURTA]

[![Pipeline]([PIPELINE_BADGE_URL])]([PIPELINE_LINK_URL])
[![Versão](https://img.shields.io/badge/versão-1.0.0-blue.svg)](./CHANGELOG.md)
[![Licença](https://img.shields.io/badge/licença-Proprietária-red.svg)]()

---

## 📑 Sumário

- [Visão geral](#-visão-geral)
- [Stack](#-stack)
- [Estrutura do projeto](#-estrutura-do-projeto)
- [Pré-requisitos](#-pré-requisitos)
- [Setup inicial](#-setup-inicial)
- [Comandos](#-comandos)
- [Configuração (.env)](#-configuração-env)
- [Banco de dados](#-banco-de-dados)
- [Deploy](#-deploy)
- [Troubleshooting](#-troubleshooting)
- [Contribuindo](#-contribuindo)

---

## 🎯 Visão geral

[DESCRICAO_DETALHADA]

**URLs por ambiente**:
- DEV: [URL_DEV]
- HML: [URL_HML]
- PROD: [URL_PROD]

---

## 🛠️ Stack

- **Frontend**: Vite + React + TypeScript
- **Backend**: [BACKEND]
- **Banco (PROD)**: PostgreSQL 16
- **Banco (DEV)**: SQLite
- **CI/CD**: [CI_PLATFORM_LABEL]
- **Servidor**: Linux (Ubuntu/Rocky) + systemd + nginx

---

## 📂 Estrutura do projeto

<pre>
.
├── <a href="./.claude">📁 .claude</a>                  <i>instruções path-scoped pro Claude Code</i>
├── <a href="./[CI_CONFIG_FILE]">📄 [CI_CONFIG_FILE]</a>           <i>pipeline de deploy</i>
├── <a href="./database">📁 database</a>                 <i>configurações específicas de banco</i>
├── <a href="./docs">📁 docs</a>                     <i>documentação adicional</i>
├── <a href="./prisma">📁 prisma</a>                   <i>ORM (se aplicável)</i>
│   ├── <a href="./prisma/migrations">📁 migrations</a>          <i>migrations versionadas</i>
│   └── <a href="./prisma/seeds">📁 seeds</a>               <i>dados iniciais (idempotentes)</i>
├── <a href="./scripts">📁 scripts</a>                  <i>scripts utilitários (deploy, backup, etc.)</i>
├── <a href="./src">📁 src</a>                      <i>código-fonte</i>
│   ├── <a href="./src/common">📁 common</a>              <i>filtros, guards, interceptors compartilhados</i>
│   ├── <a href="./src/config">📁 config</a>              <i>configuração tipada (.env loader)</i>
│   ├── <a href="./src/modules">📁 modules</a>             <i>features (cada uma com controller/service/repo)</i>
│   └── <a href="./src/main.ts">📄 main.ts</a>             <i>entrypoint da aplicação</i>
├── <a href="./test">📁 test</a>                     <i>testes E2E e integração</i>
├── <a href="./specs">📁 specs</a>                    <i>Spec-Driven Development (constitution + specs por feature)</i>
├── <a href="./CHANGELOG.md">📄 CHANGELOG.md</a>              <i>histórico de mudanças (Keep a Changelog)</i>
├── <a href="./CLAUDE.md">📄 CLAUDE.md</a>                 <i>contexto do projeto pro Claude Code</i>
├── <a href="./AGENTS.md">📄 AGENTS.md</a>                 <i>contexto para agentes não-Claude (Codex/Cursor/Gemini)</i>
├── <a href="./.env.example">📄 .env.example</a>              <i>template de variáveis de ambiente</i>
├── <a href="./.claudeignore">📄 .claudeignore</a>             <i>o que o Claude deve ignorar</i>
├── <a href="./renovate.json">📄 renovate.json</a>             <i>config do Renovate (atualizações)</i>
└── <a href="./package.json">📄 package.json</a>
</pre>

---

## ✅ Pré-requisitos

- **Node.js** 20+ (gerenciado via `nvm`)
- **pnpm** 9+
- **PostgreSQL** 16+ (PROD/HML), opcional em DEV (SQLite cobre)
- **Git**
- [GIT_ACCESS_LINE]

---

## 🚀 Setup inicial

```bash
# 1. Clonar o repositório
git clone [GIT_CLONE_URL]
cd [projeto]

# 2. Instalar dependências
[BACKEND_INSTALL_CMD]

# 3. Criar arquivo .env
cp .env.example .env
vi .env  # ajustar valores locais

# 4. Inicializar banco de desenvolvimento (SQLite)
[BACKEND_MIGRATE_CMD]
[BACKEND_SEED_CMD]

# 5. Subir aplicação
[BACKEND_DEV_CMD]
```

Aplicação disponível em `http://localhost:3000/[nome-app]/`.

---

## 📜 Comandos

<!-- Comandos principais preenchidos pelo semente conforme o backend escolhido.
     As demais linhas são exemplos Node — ajustar à sua stack. -->

### Desenvolvimento
| Comando | Descrição |
|---|---|
| `[BACKEND_DEV_CMD]` | Sobe app em modo watch |
| `[BACKEND_BUILD_CMD]` | Build de produção |
| `pnpm run start` | Roda o build (testar antes de deploy) |
| `pnpm run lint` | ESLint |
| `pnpm run format` | Prettier |

### Testes
| Comando | Descrição |
|---|---|
| `[BACKEND_TEST_CMD]` | Testes unitários |
| `pnpm run test:watch` | Modo watch |
| `pnpm run test:cov` | Com cobertura |
| `pnpm run test:e2e` | End-to-end |

### Banco
| Comando | Descrição |
|---|---|
| `[BACKEND_MIGRATE_CMD]` | Aplicar migrations pendentes |
| `pnpm run db:rollback` | Reverter última migration |
| `[BACKEND_SEED_CMD]` | Popular dados iniciais (idempotente) |
| `pnpm run db:reset` | ⚠️ Apagar banco DEV e recriar do zero |

---

## ⚙️ Configuração (`.env`)

Modelos de referência: [DotEnvManager](https://github.com/dasilva95Ro/DotEnvManager)

| Variável | Descrição | Exemplo |
|---|---|---|
| `NODE_ENV` | Ambiente | `development` |
| `PORT` | Porta da aplicação | `3000` |
| `APP_BASE_PATH` | Path base | `/[nome-app]` |
| `DATABASE_URL` | Connection string | `postgres://user:pass@host:5432/db` |
| `JWT_SECRET` | Segredo do JWT | `gerar-com-openssl-rand-base64-32` |
| `LOG_LEVEL` | Nível de log | `info` |

Ver `.env.example` para a lista completa.

---

## 🗄️ Banco de dados

### Desenvolvimento (SQLite)
Arquivo local em `./data/dev.sqlite`. Gitignored. Recriar a qualquer momento com `pnpm run db:reset`.

### Produção (PostgreSQL)
- Encoding: `UTF-8`
- Timezone: `America/Sao_Paulo`
- Migrations aplicadas via CI antes do deploy da aplicação

### Backup manual (PROD)
```bash
pg_dump -Fc -h [host] -U [user] -d [db] -f backup-$(date +%Y%m%d-%H%M%S).dump
```

---

## 🚢 Deploy

### Ambientes
| Branch | Ambiente | Trigger |
|---|---|---|
| `develop` | DEV | push automático |
| `staging` | HML | push automático |
| `production` ou `main` | PROD | manual no GitLab |

### Estrutura no servidor Linux
- Código: `/opt/projetos/[NOME_DO_PROJETO]/Backend/`
- Frontend buildado: `/var/www/html/[nome-app]/`
- Service: `/etc/systemd/system/[nome-app].service`

### Service (systemd)
```bash
sudo systemctl start [nome-app]
sudo systemctl stop [nome-app]
sudo systemctl restart [nome-app]
sudo systemctl status [nome-app]
sudo journalctl -u [nome-app] -f   # acompanhar logs em tempo real
```

### Rollback rápido
Backups ficam em `/var/www/html/[nome-app].bak-YYYYMMDD-HHMMSS/` (últimos 5).
```bash
sudo rm -rf /var/www/html/[nome-app]
sudo cp -R /var/www/html/[nome-app].bak-[timestamp] /var/www/html/[nome-app]
sudo systemctl restart [nome-app]
```

---

## 🔧 Troubleshooting

### "EADDRINUSE: address already in use :::3000"
Outra instância da aplicação está rodando.
```bash
lsof -i :3000          # identificar o PID
kill -9 [PID]          # encerrar
```

### Build falha com "JavaScript heap out of memory"
Aumentar memória do Node:
```bash
export NODE_OPTIONS="--max-old-space-size=6144"
pnpm run build
```

### Migrations não aplicam em PROD
- Verificar conexão com banco (`psql` direto)
- Verificar permissões do usuário do banco (precisa `CREATE` em schema)
- Logs: `journalctl -u [nome-app] -n 200`

### Health check falhando após deploy
```bash
curl -v http://localhost:3000/[nome-app]/api/health
sudo journalctl -u [nome-app] -n 100 --no-pager
```

---

## 🤝 Contribuindo

1. Criar branch a partir de `develop`: `git checkout -b feat/[descrição-curta]`
2. Commits no estilo imperativo em pt-BR: `git commit -m "Adiciona validação no endpoint X"`
3. Atualizar `CHANGELOG.md` na seção `[Unreleased]`
4. Garantir que `pnpm run test` e `pnpm run lint` passam
5. Abrir [MR_OR_PR] para `develop`

---

## 📄 Licença

[LICENCA_TEXTO]

---

## 👥 Mantenedores

- [NOME_MANTENEDOR], [[EMAIL_MANTENEDOR]](mailto:[EMAIL_MANTENEDOR])
