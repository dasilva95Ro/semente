# Spec-Driven Development (specs/)

Esta pasta é a espinha dorsal de **SDD** do projeto: as regras fixas e as
especificações por feature que todo agente de IA (e humano) deve seguir antes de
tocar no código.

## Arquivos

| Arquivo | Papel |
|---|---|
| `constitution.md` | Regras **não-negociáveis** do projeto (O QUE fazer/não fazer). Preencher uma vez, no início. |
| `_template/spec.md` | Template de spec por feature. Não editar; copiar. |
| `<feature>.md` | Uma spec por feature, criada a partir do template. |

## Fluxo

1. **Ler `constitution.md`**. Sempre, antes de qualquer alteração de código.
2. **Criar a spec da feature**: copiar `_template/spec.md` para `specs/<slug>.md` e
   preencher Contexto, Escopo, Comportamento (EARS), Critérios de aceite e Restrições.
3. **Coordinator** preenche a seção *Plano* (tabela de tasks) e coordena a execução.
4. **Verifier** exercita o resultado de ponta a ponta e preenche a seção *Verificação*
   com evidência real, antes do merge.

## Relação com CLAUDE.md / AGENTS.md

- `CLAUDE.md` e `AGENTS.md` configuram **como** o agente trabalha.
- `constitution.md` define **o que** o sistema deve fazer.
- Em conflito, **a constituição prevalece**.
