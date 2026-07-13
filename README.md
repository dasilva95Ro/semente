<div align="center">

# 🌱 Semente

**Scaffolding de instruções e automações para agentes de IA.**
Planta, em um comando, a espinha dorsal de um projeto novo, com `CLAUDE.md`, `AGENTS.md`, rules path-scoped e specs de Spec-Driven Development já preenchidos.

<br/>

![Linux](https://img.shields.io/badge/Linux-333333?style=flat&logo=linux&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-000000?style=flat&logo=apple&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-0078D6?style=flat&logo=windows&logoColor=white)
&nbsp;
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat&logo=gnubash&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=flat&logo=powershell&logoColor=white)
&nbsp;
![Claude Code](https://img.shields.io/badge/Claude_Code-D97757?style=flat&logo=anthropic&logoColor=white)
![AGENTS.md](https://img.shields.io/badge/AGENTS.md-multi--provedor-6E56CF?style=flat)
![SDD](https://img.shields.io/badge/SDD-ready-2EA043?style=flat)

<sub>Convenções pessoais de <a href="https://github.com/dasilva95Ro">Rodrigo Santos</a></sub>

</div>

---

## 📦 O que tem aqui

Contém quatro peças:

1. **`global/`**, preferências universais, aplicadas uma vez por máquina
2. **`templates/`**, template completo (CLAUDE.md, AGENTS.md, README, rules, specs SDD) para copiar em projetos novos
3. **`aliases/`**, script `semente`, que automatiza a cópia do template e preenche os placeholders interativamente
4. **`install.sh` / `install.ps1`**, instaladores one-liner (Linux/Windows)

---

## 📂 Estrutura completa

<pre>
.
├── <a href="./README.md">📄 README.md</a>
├── <a href="./install.sh">📄 install.sh</a>                <i>instalador one-liner (Linux/macOS)</i>
├── <a href="./install.ps1">📄 install.ps1</a>               <i>instalador one-liner (Windows)</i>
├── <a href="./global/CLAUDE.md">📄 global/CLAUDE.md</a>
├── <a href="./templates">📁 templates</a>
│   ├── <a href="./templates/CLAUDE.md">📄 CLAUDE.md</a>
│   ├── <a href="./templates/AGENTS.md">📄 AGENTS.md</a>              <i>entrypoint multi-provedor (Codex/Cursor/Gemini)</i>
│   ├── <a href="./templates/README.md">📄 README.md</a>
│   ├── <a href="./templates/CHANGELOG.md">📄 CHANGELOG.md</a>
│   ├── <a href="./templates/.claudeignore">📄 .claudeignore</a>
│   ├── <a href="./templates/specs">📁 specs</a>                 <i>Spec-Driven Development</i>
│   │   ├── <a href="./templates/specs/constitution.md">📄 constitution.md</a>    <i>regras não-negociáveis</i>
│   │   ├── <a href="./templates/specs/README.md">📄 README.md</a>
│   │   └── <a href="./templates/specs/_template/spec.md">📄 _template/spec.md</a>  <i>template de spec por feature</i>
│   └── <a href="./templates/.claude/rules">📁 .claude/rules</a>
│       ├── <a href="./templates/.claude/rules/deploy.md">📄 deploy.md</a>
│       ├── <a href="./templates/.claude/rules/database.md">📄 database.md</a>
│       ├── <a href="./templates/.claude/rules/security.md">📄 security.md</a>
│       ├── <a href="./templates/.claude/rules/logging.md">📄 logging.md</a>
│       ├── <a href="./templates/.claude/rules/testing.md">📄 testing.md</a>
│       ├── <a href="./templates/.claude/rules/dependencies.md">📄 dependencies.md</a>
│       └── <a href="./templates/.claude/rules/changelog.md">📄 changelog.md</a>
└── <a href="./aliases">📁 aliases</a>
    ├── <a href="./aliases/windows/semente.ps1">📄 windows/semente.ps1</a>
    ├── <a href="./aliases/windows/semente.bat">📄 windows/semente.bat</a>
    └── <a href="./aliases/linux/semente.sh">📄 linux/semente.sh</a>
</pre>

---

## 🚀 Instalação

### Instalação rápida (one-liner)

O instalador clona o repo, aplica o `CLAUDE.md` global e registra o alias `semente` no PATH. Tudo em um comando.

**Linux / macOS:**
```bash
curl -fsSL https://raw.githubusercontent.com/dasilva95Ro/Semente/main/install.sh | bash
```

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/dasilva95Ro/Semente/main/install.ps1 | iex
```

Ao final, o instalador imprime uma **checagem** (`[ OK ]` / `[FALHA]`) do repo clonado, do `CLAUDE.md` global, do alias e do PATH. Se algo não pôde ser configurado automaticamente (ex.: PATH), mostra como ajustar à mão. Depois, abra um novo terminal (ou `source ~/.profile` no Linux) e teste com `semente`. Verifique o `CLAUDE.md` global em qualquer sessão do Claude Code com `/memory` → deve aparecer em **User memory**.

**Se você já tem um `CLAUDE.md` global** (ou outro arquivo que conflite), o instalador **pergunta** se quer manter o seu ou usar o do semente. Optando pelo do semente, ele **faz backup** do seu antes de substituir:
- **Linux/macOS**: na raiz do seu `$HOME` (`~/CLAUDE.md.backup-AAAAMMDD-HHMMSS`)
- **Windows**: na sua pasta **Documentos** (`CLAUDE.md.backup-AAAAMMDD-HHMMSS`)

Assim você sempre consegue recuperar sua configuração anterior.

> **Detalhes**: os instaladores são idempotentes; rodar de novo atualiza o repo (`git pull`) e só mexe no que mudou (arquivos idênticos são pulados). Diretórios de instalação: `~/.local/share/semente` (Linux) e `%LOCALAPPDATA%\semente` (Windows). Overrides via variável de ambiente: `SEMENTE_HOME`, `SEMENTE_REPO_URL` e `SEMENTE_FORCE=1` (substitui conflitos, com backup, sem perguntar, útil em ambiente não-interativo).

<details>
<summary>Instalação manual (alternativa)</summary>

**1. Clonar o repositório**
```bash
git clone https://github.com/dasilva95Ro/Semente.git
cd semente
```

**2. Aplicar o `CLAUDE.md` global**

Linux:
```bash
mkdir -p ~/.claude && cp ./global/CLAUDE.md ~/.claude/CLAUDE.md
```
Windows (PowerShell):
```powershell
mkdir $env:USERPROFILE\.claude -Force
Copy-Item .\global\CLAUDE.md "$env:USERPROFILE\.claude\CLAUDE.md"
```

**3. Instalar o alias `semente`**

Linux:
```bash
mkdir -p ~/.local/bin
ln -sf "$(pwd)/aliases/linux/semente.sh" ~/.local/bin/semente
chmod +x aliases/linux/semente.sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
```
Windows: adicionar `...\semente\aliases\windows` ao PATH do usuário e liberar scripts com `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`.

> Os scripts localizam o `templates` automaticamente a partir da própria posição dentro do repo (via `readlink -f` no Linux, `$PSScriptRoot` no Windows). Não importa onde o repo foi clonado. Para apontar manualmente, defina `SEMENTE_TEMPLATE_PATH`.

</details>

---

## 🌱 Uso do `semente`

Digitar `semente` no terminal (Windows ou Linux) abre o menu interativo:

```text
  🌱  S E M E N T E
  ────────────────────────────────────────

  O que deseja fazer?

  1) Plantar projeto novo (neste diretorio)
  2) Atualizar o semente (git pull)
  3) Configurar defaults pessoais
  4) Diagnostico (doctor)
  5) Sobre / ajuda
  0) Sair
```

Cada ação também existe como subcomando direto:

| Comando | Ação |
|---|---|
| `semente` | Abre o menu interativo |
| `semente plantar` (aliases: `new`, `init`) | Planta a estrutura de projeto no diretório atual |
| `semente update` | Atualiza o semente (`git pull` na instalação) |
| `semente config` | Cria/edita os defaults pessoais (`semente.defaults`) |
| `semente doctor` | Diagnóstico da instalação (`[ OK ]` / `[FALHA]` / `[AVISO]`) |
| `semente help` | Ajuda e variáveis de ambiente |

### Plantando um projeto

Dentro da raiz de um projeto novo (vazio ou em estágio inicial):

```bash
cd ~/projetos/novo-projeto    # ou caminho equivalente no Windows
semente plantar
```

O plantio pergunta em **5 etapas**: Projeto (nome, slug, descrição), Stack, Git/hospedagem (GitHub, GitLab.com, GitLab self-hosted ou outro), URLs por ambiente e Mantenedor (nome e email, ambos opcionais). Na etapa de Stack você escolhe o **tipo de projeto** (fullstack, somente frontend ou somente backend); havendo backend, um menu com presets: **NestJS, Spring Boot, FastAPI, Express, Go, Ruby, R** ou **Outro** (digitando o nome livremente). Cada preset preenche os comandos de install/dev/build/test/migrate/seed correspondentes nos arquivos gerados; projetos só de uma camada recebem `N/A` na outra. No final, o script mostra um **resumo e pede confirmação antes de gravar qualquer arquivo**; só então copia o `templates/` inteiro, substitui todos os placeholders e inicializa o `git` na branch `develop`. Nada é instalado automaticamente: o encerramento apenas sugere ferramentas opcionais (Headroom, stop-slop, plugins) para instalar depois, se quiser.

O projeto plantado já vem com a espinha dorsal de **Spec-Driven Development (SDD)**:

- `specs/constitution.md`, regras não-negociáveis do projeto (**o que** o sistema faz). Preencher uma vez.
- `specs/_template/spec.md`, template de spec por feature (EARS, critérios de aceite, plano, verificação).
- `AGENTS.md`, entrypoint para agentes não-Claude (Codex/OpenAI, Cursor, Gemini) apontando para a mesma `constitution.md`.

O `CLAUDE.md` e o `AGENTS.md` gerados já instruem o agente a **ler `specs/constitution.md` antes de qualquer alteração de código**.

### Defaults pessoais/corporativos

O repositório público é **neutro**: não traz nome de mantenedor nem domínio de empresa embutidos. Para pré-preencher esses campos nos prompts, rode `semente config` (cria/edita o arquivo interativamente) ou crie um arquivo de defaults **local** (gitignored) a partir do exemplo:

```bash
cp aliases/semente.defaults.example aliases/semente.defaults
# edite aliases/semente.defaults com seu nome, email e domínio de GitLab interno
```

O `semente` procura o arquivo nesta ordem (o primeiro encontrado vence):

1. `$SEMENTE_DEFAULTS` (caminho explícito)
2. `~/.config/semente/semente.defaults` (Linux/macOS) ou `%APPDATA%\semente\semente.defaults` (Windows)
3. `aliases/semente.defaults` (dentro do repo)

Chaves disponíveis: `MAINTAINER_DEFAULT`, `MAINTAINER_EMAIL_DEFAULT`, `GITLAB_DOMAIN`, `GITLAB_EMPRESA`, `GITLAB_GROUP_EXAMPLE`. Sem esse arquivo, os prompts simplesmente perguntam tudo sem defaults. O `semente.defaults` é ignorado pelo git; só o `.example` é versionado.

---

## 🧠 Como o Claude Code carrega os arquivos

| Arquivo | Quando carrega |
|---|---|
| `~/.claude/CLAUDE.md` | Toda sessão, em qualquer projeto |
| `<projeto>/CLAUDE.md` | Ao abrir o Claude Code dentro do projeto |
| `<projeto>/.claude/rules/*.md` | Apenas quando o Claude edita arquivos que casam com `paths:` no frontmatter |

A path-scoping das rules economiza tokens: regras de deploy só entram em contexto ao editar pipelines; regras de banco só ao mexer em migrations; e assim por diante.

---

## 🔧 Manutenção

- Revisar a cada 1-2 meses: remover regras que já viraram automáticas, adicionar lições aprendidas
- Correção repetida em sessões diferentes → candidata a entrar no `CLAUDE.md` global
- Regra específica de um projeto → entra só no `CLAUDE.md` daquele projeto
- Manter cada arquivo abaixo de 200 linhas (acima disso a aderência do Claude cai)

---

## 📌 Plugins recomendados (Claude Code)

```bash
/plugin install lsp@claude-plugins-official
/plugin install commit-commands@claude-plugins-official
/plugin install security-guidance@claude-plugins-official
/plugin marketplace add upstash/context7
/plugin install context7@context7
```

---

## 🔗 Indicações

Projetos que inspiram e complementam o semente:

- [headroom](https://github.com/headroomlabs-ai/headroom): compressão de contexto para agentes de IA (menos tokens, mesmas respostas). Instalação manual e opcional (`pip install "headroom-ai[all]"`); o wrapper `scripts/dev-claude` dos projetos plantados o utiliza automaticamente se estiver instalado.
- [stop-slop](https://github.com/hardikpandya/stop-slop): skill para remover "AI tells" da prosa gerada por agentes (frases prontas, clichês estruturais, ritmo monótono). Útil em projetos com conteúdo escrito por IA.
