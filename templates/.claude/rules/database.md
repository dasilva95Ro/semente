---
paths:
  - "migrations/**"
  - "src/database/**"
  - "src/models/**"
  - "src/entities/**"
  - "seeds/**"
  - "**/*.sql"
---

# Regras de Banco de Dados

## Ambientes
- **Produção**: PostgreSQL
- **Desenvolvimento**: SQLite (arquivo local, gitignored em `./data/dev.sqlite`)
- Connection string sempre via `.env` → `DATABASE_URL`
- **Atenção a diferenças** entre SQLite e PG: JSON columns, full-text search, tipos específicos. Quando usar feature exclusiva de PG, documentar e prever fallback ou testar em PG localmente.

## Timezone
- Backend e banco em `America/Sao_Paulo`
- Colunas de data sempre `TIMESTAMPTZ` (PG) ou `DATETIME` com convenção UTC + conversão na aplicação (SQLite)

## Migrations
- Toda alteração de schema **deve** ser uma migration versionada
- **Nunca** rodar `db:push`, `synchronize: true`, ou `hibernate.hbm2ddl.auto=update` em produção
- Nome do arquivo: `[timestamp]_[descricao_imperativa].sql`
  - Ex.: `20260517_120000_adiciona_tabela_usuarios.sql`
- Toda migration deve ter `up` e `down` (reversível)
- Antes de aplicar em PROD: rodar `EXPLAIN` em queries pesadas afetadas pela mudança

## Seeds
- Diretório: `./seeds/`
- Devem ser **idempotentes**: rodar 2x não duplica dados
  - PostgreSQL: `INSERT ... ON CONFLICT (id) DO NOTHING`
  - SQLite: `INSERT OR IGNORE`
- Separar por ambiente: `./seeds/dev/`, `./seeds/hml/`, `./seeds/prod/`
- Seeds de PROD devem rodar apenas dados de referência (categorias, status, etc.), nunca dados de teste

## Convenções de nomenclatura
- Tabelas: `snake_case`, plural; ex.: `usuarios`, `pedidos_itens`
- Colunas: `snake_case`; ex.: `nome_completo`, `data_nascimento`
- Chave primária: `id` (BIGSERIAL em PG, INTEGER PRIMARY KEY AUTOINCREMENT em SQLite)
- Timestamps em **toda** tabela: `created_at`, `updated_at`, `deleted_at` (soft delete quando aplicável)
- FK: `[tabela_singular]_id`; ex.: `usuario_id`, `pedido_id`

## Índices
- Sempre indexar FKs
- Indexar colunas usadas em `WHERE` frequente ou `ORDER BY`
- Comentar índice no SQL explicando o motivo

## Antes de criar migration que altera dados existentes
- **Sempre** confirmar comigo o impacto
- Sugerir backup antes: `pg_dump -Fc -f backup-$(date +%Y%m%d).dump [database]`
- Em PROD: exigir aprovação manual no pipeline

## Queries
- **Sempre** parametrizadas (nunca string concatenation). Ver `security.md`
- Raw queries só com justificativa documentada em comentário
- Queries com `JOIN` em mais de 3 tabelas: revisar com `EXPLAIN ANALYZE`
