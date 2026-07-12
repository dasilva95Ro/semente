---
paths:
  - "src/api/**"
  - "src/controllers/**"
  - "src/auth/**"
  - "src/middleware/**"
  - "src/guards/**"
  - "**/dto/**"
  - "**/*Controller.*"
  - "**/*Resolver.*"
---

# Regras de Segurança

## Validação de inputs (obrigatória)
Todo endpoint (GET, POST, PUT, PATCH, DELETE) valida inputs antes de processar.

- **NestJS**: `class-validator` + `class-transformer` + `ValidationPipe` global com `whitelist: true, forbidNonWhitelisted: true`
- **Spring Boot**: `@Valid` + Bean Validation (`@NotNull`, `@Size`, `@Email`, etc.)
- **Frontend (Vite/React)**: validar com `zod` antes de submeter; nunca confiar só no frontend

DTOs ficam em `[modulo]/dto/`, um por operação (CreateXDto, UpdateXDto, etc.)

## Autenticação
- JWT com expiração curta (15-30 min) + refresh token (7 dias)
- Senhas: hash com `bcrypt` (cost ≥ 12) ou `argon2`
- **Nunca** logar senhas, tokens, ou dados sensíveis (mascarar em logs)
- **Nunca** commitar `.env`, chaves privadas, ou JWT secrets

## Autorização
- RBAC ou ABAC explícito, nunca implícito
- NestJS: `Guards` + `@Roles()` decorator
- Spring: `@PreAuthorize("hasRole('ADMIN')")`
- **Sempre** verificar ownership antes de operações em recursos (`GET /pedidos/:id` valida `userId`)

## Headers HTTP
- CORS configurado explicitamente, **nunca** `*` em produção
  - Whitelist de origins por ambiente (vinda do `.env`)
- `helmet` (Node) ou equivalente Java para:
  - `X-Content-Type-Options: nosniff`
  - `X-Frame-Options: DENY`
  - `Strict-Transport-Security` (HSTS)
- HTTPS obrigatório em produção (redirect 80 → 443 no nginx)

## SQL Injection
- **Sempre** queries parametrizadas (`$1`, `$2` em PG; `?` em SQLite)
- ORM: usar query builder ou repositórios; evitar `query()` raw
- Se raw query for inevitável: documentar motivo no comentário e revisar

## Rate limiting
- Aplicar em **todos** os endpoints públicos
- Mais restritivo em: login, registro, recuperação de senha, qualquer endpoint que consome recurso caro
- Sugestão:
  - NestJS: `@nestjs/throttler`
  - Spring: `bucket4j` ou `resilience4j-ratelimiter`

## Sanitização de output
- Evitar retornar campos sensíveis (senha hasheada, tokens) em respostas
- NestJS: usar `class-transformer` com `@Exclude()` nas entities
- Spring: DTOs de resposta sempre separados das entities

## Logs
- Estruturados em JSON em produção
- **Nunca** logar: senhas, tokens, CPF/CNPJ completo, cartão, segredos
- Mascarar dados sensíveis: `***@email.com`, `123.***.***-45`
- Correlation ID por request para rastreabilidade

## Antes de qualquer mudança em auth/autorização
- **Listar** os endpoints afetados
- **Confirmar** o impacto antes de modificar
- Após mudança: rodar testes de segurança (ou criar se não existirem)

## Dependências
- Rodar `npm audit` / `mvn dependency-check` antes de cada release
- Vulnerabilidades **High/Critical**: bloquear deploy
- Atualizações de dependências em PR separado, nunca junto com feature
