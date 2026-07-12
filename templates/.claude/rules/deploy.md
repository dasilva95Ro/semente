---
paths:
  - ".gitlab-ci.yml"
  - ".github/workflows/**"
  - "deploy/**"
  - "scripts/deploy/**"
  - "**/*.service"
  - "Dockerfile"
  - "docker-compose*.yml"
---

# Regras de Deploy

## Estrutura padrão em servidor Linux
- Frontend (código-fonte): `/opt/projetos/[NOME_DO_PROJETO]/Frontend/`
- Backend (código-fonte): `/opt/projetos/[NOME_DO_PROJETO]/Backend/`
- Frontend buildado servido por nginx/apache em: `/var/www/html/[nome-app]/`
- Logs da aplicação: `journalctl -u [nome-app]` ou `/var/log/[nome-app]/`

## Pipeline GitLab CI: convenções
- **Stages padrão**: `lint → test → build → deploy_dev → deploy_hml → deploy_prod`
- **Encadeamento automático**: ao disparar o **primeiro stage manualmente** (ou via push), os subsequentes rodam automaticamente **até** o próximo gate manual
- **Gates manuais obrigatórios**: apenas `deploy_prod`
- Para encadear automático: usar `when: on_success` (padrão) e remover `when: manual` dos stages intermediários

## Branches → ambientes
| Branch | Ambiente | Auto-deploy |
|---|---|---|
| `develop` | DEV | ✅ |
| `staging` | HML | ✅ |
| `production` ou `main` | PROD | ❌ (manual) |

## Variáveis de ambiente no GitLab
- Vão em **Settings → CI/CD → Variables**
- Marcar como **Protected** as que devem rodar só em branches protegidas
- Marcar como **Masked** as sensíveis (tokens, senhas)
- Convenção de nomes de URL: `DEPLOY_URL_DEV`, `DEPLOY_URL_HML`, `DEPLOY_URL_PROD`

## Antes de gerar pipeline novo
**Perguntar ao usuário**:
1. URL final em DEV
2. URL final em HML
3. URL final em PROD
4. Existe runner dedicado? (tag específica)
5. Path base da aplicação (ex.: `/myapp/`)

## Mensagem final do pipeline
Todo job de deploy deve terminar com:
```yaml
- echo "✅ Deploy concluído para $CI_ENVIRONMENT_NAME"
- echo "🔗 Para testar, acessar: $DEPLOY_URL"
```

Onde `$DEPLOY_URL` é resolvido por ambiente via regras `rules:` ou `variables:` por job.

## Rollback (antes de cada deploy)
Sempre fazer backup antes de sobrescrever:
```bash
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
cp -R /var/www/html/[nome-app] /var/www/html/[nome-app].bak-$TIMESTAMP
# manter apenas os 5 backups mais recentes
ls -t /var/www/html/[nome-app].bak-* | tail -n +6 | xargs -r rm -rf
```

## Systemd (backend Linux)
Arquivo: `/etc/systemd/system/[nome-app].service`

Convenções:
- `Restart=on-failure`
- `RestartSec=10`
- `WorkingDirectory=/opt/projetos/[NOME]/Backend`
- `User=` dedicado (nunca root, criar `useradd --system [nome-app]`)
- `EnvironmentFile=/opt/projetos/[NOME]/Backend/.env`
- `StandardOutput=journal`, `StandardError=journal`

Comandos esperados:
- `sudo systemctl start [nome-app]`
- `sudo systemctl stop [nome-app]`
- `sudo systemctl restart [nome-app]`
- `sudo systemctl status [nome-app]`
- `sudo journalctl -u [nome-app] -f`

## Build do frontend
- Sempre `pnpm run build` (ou `npm run build`) antes de copiar para `/var/www/html/`
- Criar `.env` a partir das variáveis do GitLab no job (nunca commitar)
- Para builds pesados: `export NODE_OPTIONS="--max-old-space-size=6144"`
- Usar `--frozen-lockfile` (pnpm) ou `npm ci` (não `npm install`)

## Health check pós-deploy
Após copiar arquivos e reiniciar serviço, validar com:
```bash
curl -fsS "https://[host]/[nome-app]/api/health" | grep -q '"status":"ok"' \
  && echo "✅ Health check OK" \
  || (echo "❌ Health check falhou, rollback" && exit 1)
```
