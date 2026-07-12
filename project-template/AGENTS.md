# AGENTS.md: [NOME_DO_PROJETO]

Instruções para agentes de IA neste projeto (OpenAI Codex, Cursor, Gemini e outros
que leem `AGENTS.md`). O **Claude Code** usa o `CLAUDE.md`; ambos deferem à mesma
fonte da verdade.

## Fonte da verdade

**Antes de qualquer alteração de código, leia [`specs/constitution.md`](./specs/constitution.md).**
Ela define as regras não-negociáveis do projeto (stack, convenções, restrições).
Se o projeto ainda não tiver `specs/` com `constitution.md` preenchido, **avise o
usuário em vez de prosseguir**.

## Fluxo de trabalho (SDD)

1. Ler `specs/constitution.md`.
2. Para a mudança pedida, localizar a spec correspondente em `specs/`. Se não existir,
   criar uma a partir de `specs/_template/spec.md` antes de codar.
3. Respeitar as restrições explícitas: não refatorar, renomear, mover arquivos nem
   adicionar dependências fora do escopo da spec sem aprovação.
4. Só considerar pronto quando `build`, `lint` e `test` passarem e os critérios de
   aceite da spec estiverem verificados.

## Prioridade em caso de conflito

`specs/constitution.md` > spec da feature > este `AGENTS.md`.
