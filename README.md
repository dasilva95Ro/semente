<div align="center">

# 🌱 semente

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
2. **`project-template/`**, template completo (CLAUDE.md, AGENTS.md, README, rules, specs SDD) para copiar em projetos novos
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
├── <a href="./project-template">📁 project-template</a>
│   ├── <a href="./project-template/CLAUDE.md">📄 CLAUDE.md</a>
│   ├── <a href="./project-template/AGENTS.md">📄 AGENTS.md</a>              <i>entrypoint multi-provedor (Codex/Cursor/Gemini)</i>
│   ├── <a href="./project-template/README.md">📄 README.md</a>
│   ├── <a href="./project-template/CHANGELOG.md">📄 CHANGELOG.md</a>
│   ├── <a href="./project-template/.claudeignore">📄 .claudeignore</a>
│   ├── <a href="./project-template/specs">📁 specs</a>                 <i>Spec-Driven Development</i>
│   │   ├── <a href="./project-template/specs/constitution.md">📄 constitution.md</a>    <i>regras não-negociáveis</i>
│   │   ├── <a href="./project-template/specs/README.md">📄 README.md</a>
│   │   └── <a href="./project-template/specs/_template/spec.md">📄 _template/spec.md</a>  <i>template de spec por feature</i>
│   └── <a href="./project-template/.claude/rules">📁 .claude/rules</a>
│       ├── <a href="./project-template/.claude/rules/deploy.md">📄 deploy.md</a>
│       ├── <a href="./project-template/.claude/rules/database.md">📄 database.md</a>
│       ├── <a href="./project-template/.claude/rules/security.md">📄 security.md</a>
│       ├── <a href="./project-template/.claude/rules/logging.md">📄 logging.md</a>
│       ├── <a href="./project-template/.claude/rules/testing.md">📄 testing.md</a>
│       ├── <a href="./project-template/.claude/rules/dependencies.md">📄 dependencies.md</a>
│       └── <a href="./project-template/.claude/rules/changelog.md">📄 changelog.md</a>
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
curl -fsSL https://raw.githubusercontent.com/dasilva95Ro/semente/main/install.sh | bash
```

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/dasilva95Ro/semente/main/install.ps1 | iex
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
git clone https://github.com/dasilva95Ro/semente.git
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

> Os scripts localizam o `project-template` automaticamente a partir da própria posição dentro do repo (via `readlink -f` no Linux, `$PSScriptRoot` no Windows). Não importa onde o repo foi clonado. Para apontar manualmente, defina `SEMENTE_TEMPLATE_PATH`.

</details>

---

## 🌱 Uso do `semente`

Dentro da raiz de um projeto novo (vazio ou em estágio inicial):

```bash
cd ~/projetos/novo-projeto    # ou caminho equivalente no Windows
semente
```

O script pergunta interativamente: nome do projeto, slug, descrição, backend, plataforma (GitHub/GitLab/outro), grupo, URLs por ambiente, mantenedor. No final, copia o `project-template/` inteiro e substitui todos os placeholders automaticamente, incluindo inicializar o `git` na branch `develop`.

O projeto plantado já vem com a espinha dorsal de **Spec-Driven Development (SDD)**:

- `specs/constitution.md`, regras não-negociáveis do projeto (**o que** o sistema faz). Preencher uma vez.
- `specs/_template/spec.md`, template de spec por feature (EARS, critérios de aceite, plano, verificação).
- `AGENTS.md`, entrypoint para agentes não-Claude (Codex/OpenAI, Cursor, Gemini) apontando para a mesma `constitution.md`.

O `CLAUDE.md` e o `AGENTS.md` gerados já instruem o agente a **ler `specs/constitution.md` antes de qualquer alteração de código**.

### Defaults pessoais/corporativos

O repositório público é **neutro**: não traz nome de mantenedor nem domínio de empresa embutidos. Para pré-preencher esses campos nos prompts, crie um arquivo de defaults **local** (gitignored) a partir do exemplo:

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
