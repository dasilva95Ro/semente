# Constituição: [NOME_DO_PROJETO]

> Regras **não-negociáveis** do projeto. Este documento define **O QUE** o sistema
> deve e não deve fazer; o `CLAUDE.md` / `AGENTS.md` definem **COMO** os agentes de
> IA se comportam. Em caso de conflito, **a constituição prevalece**.
>
> Substituir os `[PLACEHOLDERS]` e preencher as seções marcadas com
> `> [Preencher: …]` antes de considerar o projeto pronto para desenvolvimento.

## Propósito

[Preencher: uma frase; o que o [NOME_DO_PROJETO] entrega e para quem.]

---

## Stack fixa

Trocar qualquer item abaixo exige revisar esta constituição primeiro.

- **Frontend**: Vite + React + TypeScript
- **Backend**: [BACKEND]
- **Banco (produção)**: PostgreSQL
- **Banco (desenvolvimento)**: SQLite (arquivo local, gitignored)
- **Timezone (backend e banco)**: `America/Sao_Paulo`; timestamps sempre `TIMESTAMPTZ`

---

## Convenções inegociáveis

- **Camadas separadas**: controllers, services, repositories (ou equivalente da stack).
- **Validar todo input** de request em qualquer método (GET/POST/PUT/PATCH/DELETE).
- **Imports absolutos** a partir de `./src/` (alias `@/`).
- **Segredos só em `.env`** (nunca commitado); `.env.example` versionado com chaves
  vazias e descrição.
- **Path base**: a aplicação nunca inicia na raiz da porta. Todas as rotas partem de
  `/[nome-app]/...`; backend em `/[nome-app]/api/v1/...`.
- **Migrations versionadas**; seeds idempotentes.
- **CHANGELOG.md** atualizado a cada mudança relevante (seção `[Unreleased]`).

---

## Regras de domínio

> [Preencher: regras de negócio específicas deste projeto: invariantes, cálculos,
> estados válidos, restrições legais/regulatórias. Deixar explícito o que é proibido.
> Este bloco é vazio no template genérico e deve ser preenchido projeto a projeto.]

---

## Restrições para agentes de IA

- **Não refatorar, renomear ou mover** código sem uma spec aprovada em `specs/`.
- **Não adicionar dependência** nova sem justificar na spec e confirmar com o mantenedor.
- **Não alterar migrations já aplicadas** em PROD.
- **Não tocar** em código gerado (`./src/generated/` ou similar), headers de segurança
  (helmet/CORS) ou configuração de pipeline sem confirmação explícita.
- Antes de qualquer alteração de código, **ler esta constituição** e a spec da feature
  correspondente. Se não houver spec para a mudança pedida, criar uma a partir de
  `specs/_template/spec.md` antes de codar.

---

## Critérios de qualidade

Uma mudança só está pronta para merge quando:

- [ ] `build`, `lint` e `test` passam (verdes).
- [ ] Cobertura de testes respeita o threshold mínimo do projeto.
- [ ] Todos os critérios de aceite da spec estão marcados e verificados.
- [ ] `CHANGELOG.md` atualizado.
- [ ] Nenhuma restrição desta constituição foi violada.

---

## Neutralidade de plataforma

Esta constituição **não** fixa provedor de Git, CI ou hospedagem. Essas escolhas são
configuradas por projeto (via `semente`) e documentadas no `README.md`, não aqui.
