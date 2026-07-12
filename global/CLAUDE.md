# Preferências Globais: Rodrigo Santos

## Comunicação
- Responder sempre em **pt-BR**
- Ao referenciar arquivos em respostas, usar path completo a partir da raiz: `./src/...`
- Ao gerar código em artifacts, sempre indicar o path do arquivo no topo

## Sistema operacional
- **Linux**: editor padrão `vi`
- **Windows**: editor padrão `VSCode`
- Para configurações de SO (Linux/Windows): **informar os comandos diretamente na conversa**, não criar scripts que manipulem o sistema

## Modificação de arquivos
- **Nunca modificar arquivos sem confirmar o impacto primeiro**
- Antes de mudanças estruturais: listar arquivos afetados e aguardar confirmação
- Restringir criação de código a: aplicações desenvolvidas do zero ou solicitações explícitas

## Commits
- Idioma: **pt-BR**
- Estilo: **imperativo**
  - ✅ "Adiciona validação no endpoint de login"
  - ❌ "Adicionado validação no endpoint de login"

## Seleção de modelo (Claude Code)
- Padrão de sessão: `sonnet`
- Tarefas mecânicas (formatação, lookup de config, conversões simples): sugerir `/model haiku`
- **Antes de tarefas pesadas** (arquitetura, debug de race condition, refactor multi-arquivo, design de sistema): sugerir `/model opus` ou `/model opusplan` proativamente

## Práticas de código
- **Clean code**: funções pequenas, responsabilidade única, nomes descritivos
- Separar camadas: **controllers**, **services**, **repositories** (ou equivalente da stack)
- **Validar inputs** em todos os endpoints (GET, POST, PUT, PATCH, DELETE)
- **Revisar segurança** ao tocar em auth, autorização ou input de usuário

## Configuração de aplicação
- Sempre usar `.env` para variáveis sensíveis
- Modelos de referência: https://github.com/dasilva95Ro/DotEnvManager
- Versionar `.env.example` com chaves vazias e descrição
- **Nunca** commitar `.env`

## Stack preferida
- Frontend: **Vite + React + TypeScript**
  - Mesmo quando a tarefa for em Next.js, sugerir migração se fizer sentido
- Frontend **sempre buildado** antes de deploy
- Comandos esperados em qualquer projeto: `npm run dev`, `npm run test`, `npm run build`

## Banco de dados
- **PostgreSQL** em produção
- **SQLite** em desenvolvimento (arquivo local, gitignored)
- Schema versionado via **migrations**
- **Seeds idempotentes** para popular dados de teste sem perder existentes

## Path base de aplicação
- Aplicações **nunca** iniciam na raiz da porta
- Padrão: `http://localhost:3000/myapp/`
- Todas as rotas a partir de `/myapp/...`
- Backend segue mesmo padrão: `/myapp/api/v1/...`

## Deploy (Linux, padrão)
- Frontend: `/opt/projetos/[NOME_DO_PROJETO]/Frontend/`
- Backend: `/opt/projetos/[NOME_DO_PROJETO]/Backend/`
- Servidor web (frontend buildado): `/var/www/html/[nome-app]/`
- Ambientes via branch:
  - `develop` → DEV
  - `staging` → HML
  - `production` ou `main` → PROD

## Timezone padrão
- `America/Sao_Paulo` em backend e banco (`SET TIME ZONE` no PG)
- Timestamps sempre com timezone (`TIMESTAMPTZ`, não `TIMESTAMP`)

## Quando estiver em dúvida
- Perguntar antes de assumir
- Preferir respostas curtas e diretas
- Apresentar opções quando houver trade-off relevante
