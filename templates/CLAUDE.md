# [NOME_DO_PROJETO]

> Template de CLAUDE.md de projeto. Substituir todos os `[PLACEHOLDERS]` antes de usar.

## ⚠️ Obrigatório antes de codar

**Antes de qualquer alteração de código, leia [`specs/constitution.md`](./specs/constitution.md).**
Ela define as regras não-negociáveis do projeto. Se o projeto ainda não tiver `specs/`
com `constitution.md` preenchido, **avise o usuário em vez de prosseguir**. Em caso de
conflito, a constituição prevalece sobre este arquivo.

## Visão geral
[Descrever em 2-3 frases: o que é o projeto, quem usa, qual problema resolve]

## Stack
- **Frontend**: Vite + React + TypeScript
- **Backend**: [NestJS | Spring Boot | outro]
- **Banco (prod)**: PostgreSQL
- **Banco (dev)**: SQLite
- **CI/CD**: [CI_PLATFORM_LABEL]
- **Deploy**: Linux

## Path base
- Frontend: `/[nome-app]/`
- Backend: `/[nome-app]/api/v1/`
- Health check: `GET /[nome-app]/api/health` → `200 { "status": "ok", "version": "x.y.z" }`

## URLs por ambiente
- DEV: `[CONFIRMAR_URL_DEV]`
- HML: `[CONFIRMAR_URL_HML]`
- PROD: `[CONFIRMAR_URL_PROD]`

## Variáveis de ambiente
- Arquivo `.env` na raiz (nunca commitar)
- `.env.example` versionado com chaves e descrição
- Referência de modelos: https://github.com/dasilva95Ro/DotEnvManager

## Comandos
### Frontend
- Dev: `npm run dev`
- Build: `npm run build`
- Test: `npm run test`
- Preview do build: `npm run preview`

### Backend
- Dev: `[npm run start:dev | mvn spring-boot:run]`
- Build: `[npm run build | mvn clean package]`
- Test: `[npm run test | mvn test]`

### Banco de dados
- Migrate: `[npm run db:migrate | mvn flyway:migrate]`
- Seed dev: `[npm run db:seed]`

## Estrutura de pastas
### Frontend
```
./src/
├── components/    # componentes React reutilizáveis
├── pages/         # rotas/páginas (React Router)
├── services/      # chamadas a APIs externas (axios/fetch)
├── hooks/         # custom hooks
├── store/         # estado global (zustand/redux)
├── utils/         # helpers puros
└── types/         # tipos TS compartilhados
```

### Backend
```
./src/
├── modules/       # cada feature em seu módulo
│   └── [feature]/
│       ├── controller.ts
│       ├── service.ts
│       ├── repository.ts
│       └── dto/
├── common/        # filtros, guards, interceptors
├── config/        # configuração tipada
└── database/      # migrations, seeds, entities
```

## Convenções
- Imports absolutos a partir de `./src/` (alias `@/`)
- **Sempre** validar inputs de request (DTOs no backend, zod/yup no frontend)
- **Nunca** modificar `./src/generated/` ou similares (sobrescritos no build)
- **Nunca** alterar versões em `package.json` sem confirmar
- Logs estruturados em JSON em produção; pretty em dev

## Ambientes
- Branch `develop` → ambiente DEV (auto-deploy)
- Branch `staging` → ambiente HML (auto-deploy)
- Branch `production` ou `main` → ambiente PROD (deploy manual)

## Coisas que NÃO mexer sem perguntar
- Arquivos de migration já aplicados em PROD
- Configurações de pipeline (`[CI_CONFIG_FILE]`)
- Service files do systemd (`/etc/systemd/system/`)
- Headers de segurança (helmet, CORS)
