# Spec: <NOME_DA_FEATURE>

> Template de spec por feature. Copiar para `specs/<slug-da-feature>.md` e preencher.
> Os `<placeholders>` abaixo são literais deste template (o `semente` **não** os
> substitui). Quem preenche é o desenvolvedor/agente, feature a feature.
>
> Ler `specs/constitution.md` antes de escrever esta spec.

- **Status**: rascunho | aprovada | em execução | verificada
- **Autor**: <nome>
- **Data**: <YYYY-MM-DD>

---

## 1. Contexto e objetivo

<Por que esta feature existe? Que problema resolve e para quem? Qual o resultado
esperado quando estiver pronta?>

---

## 2. Escopo

### Dentro
- <o que esta feature faz>

### Fora
- <o que explicitamente NÃO faz, evita scope creep>

---

## 3. Comportamento esperado (EARS)

Descrever cada regra no formato **EARS** ("O sistema DEVE `<ação>` QUANDO `<condição>`"):

- O sistema DEVE `<ação>` QUANDO `<condição/gatilho>`.
- O sistema DEVE `<ação>` ENQUANTO `<estado>`.
- SE `<condição de erro>`, ENTÃO o sistema DEVE `<resposta>`.

---

## 4. Critérios de aceite

Checkboxes verificáveis, cada um deve poder ser testado objetivamente:

- [ ] <critério 1: entrada X produz saída Y>
- [ ] <critério 2: erro Z retorna status/mensagem esperada>
- [ ] <critério 3: cobertura de teste da feature adicionada>

---

## 5. Restrições explícitas

Além das da `constitution.md`, esta feature **não deve**:

- [ ] Refatorar código fora do escopo desta spec.
- [ ] Renomear/mover arquivos ou símbolos existentes.
- [ ] Adicionar dependências novas sem aprovação registrada aqui.
- [ ] <outras restrições específicas desta feature>

---

## 6. Plano

> Preenchido pelo **Coordinator** antes da execução. Uma task por linha.

| # | Task | Arquivos afetados | Status |
|---|------|-------------------|--------|
| 1 | <descrição> | <caminho/arquivo> | pendente |
| 2 | <descrição> | <caminho/arquivo> | pendente |

---

## 7. Verificação

> Preenchido pelo **Verifier** antes do merge. Evidência real de execução, não
> "deveria funcionar", e sim o que foi rodado e o que foi observado.

- **O que foi executado**: <comandos/fluxos exercitados>
- **Evidência**: <saída de teste, logs, screenshot, resposta de endpoint>
- **Critérios de aceite conferidos**: <todos marcados na seção 4?>
- **Resultado**: aprovado | reprovado, <justificativa>
