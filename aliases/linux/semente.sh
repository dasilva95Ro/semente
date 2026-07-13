#!/usr/bin/env bash
# semente.sh
# Alias: semente
# CLI do semente: planta a estrutura base de projetos novos e cuida da
# propria instalacao (update, defaults pessoais, diagnostico).
#
# Uso:
#   semente                     -> menu interativo
#   semente plantar|new|init    -> planta projeto no diretorio atual
#   semente update              -> git pull na instalacao do semente
#   semente config              -> cria/edita o semente.defaults
#   semente doctor              -> diagnostico da instalacao
#   semente help                -> ajuda
#
# PARIDADE: manter comportamento identico a aliases/windows/semente.ps1.

set -euo pipefail

# ─── Resolucao do template path ─────────────────────────────────────────────
# Ordem de prioridade:
# 1. Variavel de ambiente SEMENTE_TEMPLATE_PATH (override explicito)
# 2. Relativo a localizacao REAL deste script (segue symlinks) -> ../../templates
#    Isso funciona mesmo se "semente" for um symlink em ~/.local/bin apontando
#    para o script dentro do repo clonado em qualquer pasta.
# 3. Fallback: ~/.local/share/semente/templates (dir do instalador)

SCRIPT_REAL_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_REAL_PATH")" && pwd)"
SEMENTE_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TEMPLATE_FROM_SCRIPT="$SEMENTE_ROOT/templates"

if [ -n "${SEMENTE_TEMPLATE_PATH:-}" ]; then
    TEMPLATE_PATH="$SEMENTE_TEMPLATE_PATH"
elif [ -d "$TEMPLATE_FROM_SCRIPT" ]; then
    TEMPLATE_PATH="$TEMPLATE_FROM_SCRIPT"
else
    TEMPLATE_PATH="$HOME/.local/share/semente/templates"
fi

# ─── Cores ──────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# ─── Helpers ────────────────────────────────────────────────────────────────

log() { echo -e "${GREEN}[semente]${NC} $1"; }
warn() { echo -e "${YELLOW}[semente]${NC} $1"; }
err() { echo -e "${RED}[semente]${NC} $1"; }
ok() { echo -e "  ${GREEN}[ OK ]${NC} $1"; }
fail() { echo -e "  ${RED}[FALHA]${NC} $1"; }
aviso() { echo -e "  ${YELLOW}[AVISO]${NC} $1"; }

print_banner() {
    echo ""
    echo -e "${GREEN}  🌱  S E M E N T E${NC}"
    echo -e "${GREEN}  ────────────────────────────────────────${NC}"
}

step() {
    echo ""
    echo -e "${CYAN}── Etapa $1 · $2 ──${NC}"
}

ask() {
    local label="$1"
    local default="${2:-}"
    local val=""
    if [ -n "$default" ]; then
        read -rp "$(echo -e "${YELLOW}[semente]${NC} ${label} (Enter para usar: ${default}) > ")" val
        echo "${val:-$default}"
    else
        read -rp "$(echo -e "${YELLOW}[semente]${NC} ${label} > ")" val
        echo "$val"
    fi
}

replace_in_file() {
    local file="$1"
    [ -f "$file" ] || return 0
    local tmp
    tmp=$(mktemp)
    cp "$file" "$tmp"
    for key in "${!REPLACEMENTS[@]}"; do
        OLDKEY="$key" NEWVAL="${REPLACEMENTS[$key]}" \
            perl -i -pe 'BEGIN { $o = $ENV{OLDKEY}; $n = $ENV{NEWVAL}; } s/\Q$o\E/$n/g' "$tmp"
    done
    mv "$tmp" "$file"
}

# ─── Defaults locais (pessoais/corporativos, fora do repo publico) ───────────
# Carrega o primeiro arquivo encontrado. Formato: CHAVE="valor".
# Precedencia: $SEMENTE_DEFAULTS > ~/.config/semente/semente.defaults > repo-local.

MAINTAINER_DEFAULT=""
MAINTAINER_EMAIL_DEFAULT=""
GITLAB_DOMAIN=""
GITLAB_EMPRESA=""
GITLAB_GROUP_EXAMPLE=""
DEFAULTS_FILE=""

load_defaults() {
    local file="" candidate
    for candidate in "${SEMENTE_DEFAULTS:-}" "$HOME/.config/semente/semente.defaults" "$SCRIPT_DIR/../semente.defaults"; do
        if [ -n "$candidate" ] && [ -f "$candidate" ]; then file="$candidate"; break; fi
    done
    [ -z "$file" ] && return 0
    DEFAULTS_FILE="$file"
    local key val
    while IFS='=' read -r key val; do
        key="${key#"${key%%[![:space:]]*}"}"      # remove espacos a esquerda
        case "$key" in ''|\#*) continue ;; esac
        val="${val%$'\r'}"                          # remove CR (arquivos CRLF)
        val="${val#\"}"; val="${val%\"}"            # remove aspas ao redor
        case "$key" in
            MAINTAINER_DEFAULT)       MAINTAINER_DEFAULT="$val" ;;
            MAINTAINER_EMAIL_DEFAULT) MAINTAINER_EMAIL_DEFAULT="$val" ;;
            GITLAB_DOMAIN)            GITLAB_DOMAIN="$val" ;;
            GITLAB_EMPRESA)           GITLAB_EMPRESA="$val" ;;
            GITLAB_GROUP_EXAMPLE)     GITLAB_GROUP_EXAMPLE="$val" ;;
        esac
    done < "$file"
}

# ─── Stack do projeto ───────────────────────────────────────────────────────
# PARIDADE: manter identico a aliases/windows/semente.ps1 (Select-Stack)

choose_stack() {
    echo ""
    log "Tipo de projeto:"
    echo "  1) Fullstack (frontend + backend)"
    echo "  2) Somente frontend"
    echo "  3) Somente backend"
    local choice
    choice=$(ask "Escolha uma opcao (1-3)" "1")
    case "$choice" in
        2)
            FRONTEND="Vite + React + TypeScript"
            BACKEND="N/A (projeto somente frontend)"
            BACKEND_INSTALL_CMD="N/A"
            BACKEND_DEV_CMD="N/A"
            BACKEND_BUILD_CMD="N/A"
            BACKEND_TEST_CMD="N/A"
            BACKEND_MIGRATE_CMD="N/A"
            BACKEND_SEED_CMD="N/A"
            ;;
        3)
            FRONTEND="N/A (projeto somente backend)"
            choose_backend
            ;;
        *)
            FRONTEND="Vite + React + TypeScript"
            choose_backend
            ;;
    esac
}

# ─── Presets de backend ─────────────────────────────────────────────────────
# PARIDADE: manter identico a aliases/windows/semente.ps1 (Select-Backend)

choose_backend() {
    echo ""
    log "Backend do projeto:"
    echo "  1) NestJS          5) Go"
    echo "  2) Spring Boot     6) Ruby (Rails)"
    echo "  3) FastAPI         7) R (Plumber)"
    echo "  4) Express         8) Outro (digitar)"
    while true; do
        local choice
        choice=$(ask "Escolha uma opcao (1-8)" "1")
        case "$choice" in
            1) BACKEND="NestJS + TypeORM"
               BACKEND_INSTALL_CMD="pnpm install --frozen-lockfile"
               BACKEND_DEV_CMD="pnpm run start:dev"
               BACKEND_BUILD_CMD="pnpm run build"
               BACKEND_TEST_CMD="pnpm run test"
               BACKEND_MIGRATE_CMD="pnpm run db:migrate"
               BACKEND_SEED_CMD="pnpm run db:seed"
               break ;;
            2) BACKEND="Spring Boot + JPA"
               BACKEND_INSTALL_CMD="mvn dependency:go-offline"
               BACKEND_DEV_CMD="mvn spring-boot:run"
               BACKEND_BUILD_CMD="mvn clean package"
               BACKEND_TEST_CMD="mvn test"
               BACKEND_MIGRATE_CMD="mvn flyway:migrate"
               BACKEND_SEED_CMD="A DEFINIR"
               break ;;
            3) BACKEND="FastAPI + SQLAlchemy"
               BACKEND_INSTALL_CMD="pip install -e \".[dev]\""
               BACKEND_DEV_CMD="uvicorn app.main:app --reload"
               BACKEND_BUILD_CMD="A DEFINIR"
               BACKEND_TEST_CMD="pytest"
               BACKEND_MIGRATE_CMD="alembic upgrade head"
               BACKEND_SEED_CMD="A DEFINIR"
               break ;;
            4) BACKEND="Express + Prisma"
               BACKEND_INSTALL_CMD="pnpm install --frozen-lockfile"
               BACKEND_DEV_CMD="pnpm run dev"
               BACKEND_BUILD_CMD="pnpm run build"
               BACKEND_TEST_CMD="pnpm run test"
               BACKEND_MIGRATE_CMD="pnpm prisma migrate deploy"
               BACKEND_SEED_CMD="pnpm prisma db seed"
               break ;;
            5) BACKEND="Go + sqlc/GORM"
               BACKEND_INSTALL_CMD="go mod download"
               BACKEND_DEV_CMD="go run ./cmd/server"
               BACKEND_BUILD_CMD="go build ./..."
               BACKEND_TEST_CMD="go test ./..."
               BACKEND_MIGRATE_CMD="migrate -path db/migrations up"
               BACKEND_SEED_CMD="go run ./cmd/seed"
               break ;;
            6) BACKEND="Ruby on Rails + ActiveRecord"
               BACKEND_INSTALL_CMD="bundle install"
               BACKEND_DEV_CMD="bin/rails server"
               BACKEND_BUILD_CMD="A DEFINIR"
               BACKEND_TEST_CMD="bin/rails test"
               BACKEND_MIGRATE_CMD="bin/rails db:migrate"
               BACKEND_SEED_CMD="bin/rails db:seed"
               break ;;
            7) BACKEND="R + Plumber"
               BACKEND_INSTALL_CMD="Rscript -e 'renv::restore()'"
               BACKEND_DEV_CMD="Rscript plumber.R"
               BACKEND_BUILD_CMD="A DEFINIR"
               BACKEND_TEST_CMD="Rscript -e 'testthat::test_dir(\"tests\")'"
               BACKEND_MIGRATE_CMD="A DEFINIR"
               BACKEND_SEED_CMD="A DEFINIR"
               break ;;
            8) BACKEND=""
               while [ -z "$BACKEND" ]; do
                   BACKEND=$(ask "Nome do backend/stack (ex: Elixir/Phoenix)")
                   [ -z "$BACKEND" ] && err "Nome do backend e obrigatorio."
               done
               BACKEND_INSTALL_CMD="A DEFINIR"
               BACKEND_DEV_CMD="A DEFINIR"
               BACKEND_BUILD_CMD="A DEFINIR"
               BACKEND_TEST_CMD="A DEFINIR"
               BACKEND_MIGRATE_CMD="A DEFINIR"
               BACKEND_SEED_CMD="A DEFINIR"
               break ;;
            *) warn "Opcao invalida." ;;
        esac
    done
}

# ─── Comando: plantar ────────────────────────────────────────────────────────

cmd_plantar() {
    log "Plantio de projeto novo em: $(pwd)"

    if [ ! -d "$TEMPLATE_PATH" ]; then
        err "ERRO: Template nao encontrado em:"
        err "      $TEMPLATE_PATH"
        warn "Verifique se o repo semente foi clonado corretamente,"
        warn "ou defina SEMENTE_TEMPLATE_PATH manualmente."
        exit 1
    fi

    if [ -f "./CLAUDE.md" ]; then
        warn "AVISO: CLAUDE.md ja existe neste diretorio."
        read -rp "$(echo -e "${YELLOW}[semente]${NC} Sobrescrever os arquivos existentes? (s/N) > ")" confirm
        if [[ ! "$confirm" =~ ^[sS]$ ]]; then
            warn "Operacao cancelada."
            exit 0
        fi
    fi

    load_defaults
    if [ -n "$DEFAULTS_FILE" ]; then
        log "Defaults locais carregados de: $DEFAULTS_FILE"
    fi

    # ─── Etapa 1/5: Projeto ──────────────────────────────────────────────────

    step "1/5" "Projeto"

    PROJECT_NAME=""
    while [ -z "$PROJECT_NAME" ]; do
        PROJECT_NAME=$(ask "Nome do projeto (ex: FIIWatch)")
        [ -z "$PROJECT_NAME" ] && err "Nome do projeto e obrigatorio."
    done

    SLUG_SUGERIDO=$(echo "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]' | tr -s ' ' '-')
    PROJECT_SLUG=$(ask "Slug / path base" "$SLUG_SUGERIDO")
    DESCRIPTION=$(ask "Descricao curta do projeto" "A DEFINIR")

    # ─── Etapa 2/5: Stack ────────────────────────────────────────────────────

    step "2/5" "Stack"
    choose_stack

    # ─── Etapa 3/5: Git / hospedagem ─────────────────────────────────────────

    step "3/5" "Git / hospedagem"

    echo ""
    log "Onde este projeto vai ficar hospedado?"
    echo "  1) GitHub"
    echo "  2) GitLab (gitlab.com)"
    echo "  3) GitLab self-hosted (dominio proprio)"
    echo "  4) Outro    (informar manualmente)"
    PLATFORM_CHOICE=$(ask "Escolha uma opcao (1-4)" "1")

    case "$PLATFORM_CHOICE" in
        2)
            PLATFORM="GitLab"
            GIT_DOMAIN="gitlab.com"
            EMPRESA_DEFAULT="Pessoal"
            GROUP_EXAMPLE="seu-usuario"
            ;;
        3)
            PLATFORM="GitLab"
            GIT_DOMAIN=$(ask "Dominio do GitLab self-hosted (ex: gitlab.empresa.com.br)" "$GITLAB_DOMAIN")
            EMPRESA_DEFAULT="$GITLAB_EMPRESA"
            GROUP_EXAMPLE="${GITLAB_GROUP_EXAMPLE:-grupo/projetos}"
            ;;
        4)
            PLATFORM=$(ask "Plataforma (GitHub/GitLab)" "GitHub")
            GIT_DOMAIN=$(ask "Dominio (ex: github.com, gitlab.empresa.com.br)" "github.com")
            EMPRESA_DEFAULT=""
            GROUP_EXAMPLE="organizacao/projeto"
            ;;
        *)
            PLATFORM="GitHub"
            GIT_DOMAIN="github.com"
            EMPRESA_DEFAULT="Pessoal"
            GROUP_EXAMPLE="seu-usuario"
            ;;
    esac

    GIT_GROUP=$(ask "Organizacao/Grupo (ex: ${GROUP_EXAMPLE})")
    EMPRESA=$(ask "Titular da licenca (empresa ou nome)" "$EMPRESA_DEFAULT")

    # ─── Etapa 4/5: URLs por ambiente ────────────────────────────────────────

    step "4/5" "URLs por ambiente"

    URL_DEV=$(ask "URL de DEV  (ex: http://dev.servidor.com.br/${PROJECT_SLUG})" "A DEFINIR")
    URL_HML=$(ask "URL de HML  (ex: http://hml.servidor.com.br/${PROJECT_SLUG})" "A DEFINIR")
    URL_PROD=$(ask "URL de PROD (ex: https://app.servidor.com.br/${PROJECT_SLUG})" "A DEFINIR")

    # ─── Etapa 5/5: Mantenedor ───────────────────────────────────────────────

    step "5/5" "Mantenedor"

    MAINTAINER=$(ask "Mantenedor (nome)" "${MAINTAINER_DEFAULT:-A DEFINIR}")
    EMAIL=$(ask "Email do mantenedor" "${MAINTAINER_EMAIL_DEFAULT:-A DEFINIR}")

    TODAY=$(date +%Y-%m-%d)

    # ─── Valores derivados conforme a plataforma ─────────────────────────────

    if [ "$PLATFORM" = "GitHub" ]; then
        GIT_CLONE_URL="git@${GIT_DOMAIN}:${GIT_GROUP}/${PROJECT_SLUG}.git"
        PIPELINE_BADGE_URL="https://${GIT_DOMAIN}/${GIT_GROUP}/${PROJECT_SLUG}/actions/workflows/ci.yml/badge.svg"
        PIPELINE_LINK_URL="https://${GIT_DOMAIN}/${GIT_GROUP}/${PROJECT_SLUG}/actions"
        CI_PLATFORM_LABEL="GitHub Actions"
        CI_CONFIG_FILE=".github/workflows/ci.yml"
        MR_OR_PR="Pull Request"
        GIT_ACCESS_LINE="Acesso a conta no GitHub (\`${GIT_DOMAIN}\`)"
    else
        GIT_CLONE_URL="git@${GIT_DOMAIN}:${GIT_GROUP}/${PROJECT_SLUG}.git"
        PIPELINE_BADGE_URL="https://${GIT_DOMAIN}/${GIT_GROUP}/${PROJECT_SLUG}/badges/main/pipeline.svg"
        PIPELINE_LINK_URL="https://${GIT_DOMAIN}/${GIT_GROUP}/${PROJECT_SLUG}/-/pipelines"
        CI_PLATFORM_LABEL="GitLab CI"
        CI_CONFIG_FILE=".gitlab-ci.yml"
        MR_OR_PR="Merge Request"
        GIT_ACCESS_LINE="Acesso ao GitLab (\`${GIT_DOMAIN}\`)"
    fi

    if [ -n "$EMPRESA" ]; then
        LICENCA_TEXTO="Proprietária, ${EMPRESA}. Uso interno."
    else
        LICENCA_TEXTO="Definir licença (ex.: MIT, Apache 2.0) antes da publicação."
    fi

    # ─── Resumo + confirmacao antes de gravar ────────────────────────────────

    echo ""
    log "Resumo do plantio:"
    echo ""
    echo "  Projeto   : ${PROJECT_NAME}"
    echo "  Descricao : ${DESCRIPTION}"
    echo "  Path base : /${PROJECT_SLUG}/"
    echo "  Frontend  : ${FRONTEND}"
    echo "  Backend   : ${BACKEND}"
    echo "  Plataforma: ${PLATFORM} (${GIT_DOMAIN})"
    echo "  Mantenedor: ${MAINTAINER} <${EMAIL}>"
    echo "  DEV       : ${URL_DEV}"
    echo "  HML       : ${URL_HML}"
    echo "  PROD      : ${URL_PROD}"
    echo ""

    CONFIRM_WRITE=$(ask "Confirmar e gravar os arquivos? (S/n)" "S")
    if [[ "$CONFIRM_WRITE" =~ ^[nN]$ ]]; then
        warn "Operacao cancelada. Nenhum arquivo foi criado."
        return 0
    fi

    # ─── Copia do template ───────────────────────────────────────────────────

    echo ""
    log "Plantando a estrutura do projeto..."

    shopt -s dotglob
    for item in "$TEMPLATE_PATH"/*; do
        base=$(basename "$item")
        [ "$base" = ".git" ] && continue
        dest="./$base"
        if [ -e "$dest" ]; then
            rm -rf "$dest"
        fi
        cp -R "$item" "$dest"
    done
    shopt -u dotglob

    # ─── Substituicao de placeholders ────────────────────────────────────────
    # PARIDADE: manter identico a aliases/windows/semente.ps1 ($replacements)

    log "Preenchendo placeholders..."

    declare -A REPLACEMENTS=(
        ["[NOME_DO_PROJETO]"]="$PROJECT_NAME"
        ["[nome-app]"]="$PROJECT_SLUG"
        ["[projeto]"]="$PROJECT_SLUG"
        ["[CONFIRMAR_URL_DEV]"]="$URL_DEV"
        ["[CONFIRMAR_URL_HML]"]="$URL_HML"
        ["[CONFIRMAR_URL_PROD]"]="$URL_PROD"
        ["[URL_DEV]"]="$URL_DEV"
        ["[URL_HML]"]="$URL_HML"
        ["[URL_PROD]"]="$URL_PROD"
        ["[FRONTEND]"]="$FRONTEND"
        ["[BACKEND]"]="$BACKEND"
        ["[BACKEND_INSTALL_CMD]"]="$BACKEND_INSTALL_CMD"
        ["[BACKEND_DEV_CMD]"]="$BACKEND_DEV_CMD"
        ["[BACKEND_BUILD_CMD]"]="$BACKEND_BUILD_CMD"
        ["[BACKEND_TEST_CMD]"]="$BACKEND_TEST_CMD"
        ["[BACKEND_MIGRATE_CMD]"]="$BACKEND_MIGRATE_CMD"
        ["[BACKEND_SEED_CMD]"]="$BACKEND_SEED_CMD"
        ["[PIPELINE_BADGE_URL]"]="$PIPELINE_BADGE_URL"
        ["[PIPELINE_LINK_URL]"]="$PIPELINE_LINK_URL"
        ["[CI_PLATFORM_LABEL]"]="$CI_PLATFORM_LABEL"
        ["[CI_CONFIG_FILE]"]="$CI_CONFIG_FILE"
        ["[GIT_CLONE_URL]"]="$GIT_CLONE_URL"
        ["[GIT_ACCESS_LINE]"]="$GIT_ACCESS_LINE"
        ["[MR_OR_PR]"]="$MR_OR_PR"
        ["[LICENCA_TEXTO]"]="$LICENCA_TEXTO"
        ["[NOME_MANTENEDOR]"]="$MAINTAINER"
        ["[EMAIL_MANTENEDOR]"]="$EMAIL"
        ["[DESCRICAO_CURTA]"]="$DESCRIPTION"
        ["[DESCRICAO_DETALHADA]"]="$DESCRIPTION"
        ["YYYY-MM-DD"]="$TODAY"
    )

    FILES_TO_PROCESS=(
        "./CLAUDE.md"
        "./README.md"
        "./CHANGELOG.md"
        "./AGENTS.md"
        "./specs/constitution.md"
        "./.claude/rules/deploy.md"
        "./.claude/rules/database.md"
    )

    for file in "${FILES_TO_PROCESS[@]}"; do
        replace_in_file "$file"
    done

    # ─── Inicializa git se necessario ────────────────────────────────────────

    if [ ! -d "./.git" ]; then
        log "Inicializando repositorio git..."
        git init -q
        git checkout -b develop -q 2>/dev/null || true
    fi

    chmod +x ./scripts/dev-claude.sh 2>/dev/null || true

    # ─── Encerramento ────────────────────────────────────────────────────────

    echo ""
    echo -e "${GREEN}[semente] ============================================${NC}"
    echo -e "${GREEN}[semente]   Projeto plantado com sucesso!${NC}"
    echo -e "${GREEN}[semente] ============================================${NC}"
    echo ""
    echo -e "${CYAN}[semente] Proximos passos:${NC}"
    echo "  1. Revise o CLAUDE.md e ajuste o que faltar"
    echo "  2. Revise o README.md (estrutura de pastas, stack)"
    echo "  3. Crie o .env a partir do .env.example"
    echo "  4. Abra o Claude Code: ./scripts/dev-claude.sh (ou apenas: claude)"
    echo ""
    echo -e "${CYAN}[semente] Sugestoes opcionais (instale depois, se quiser):${NC}"
    echo "  - Headroom (compressao de contexto para agentes de IA):"
    echo "      pip install \"headroom-ai[all]\"  |  https://github.com/headroomlabs-ai/headroom"
    echo "      O wrapper ./scripts/dev-claude.sh usa o Headroom automaticamente se instalado."
    echo "  - stop-slop (remove \"AI tells\" de textos gerados por IA):"
    echo "      https://github.com/hardikpandya/stop-slop"
    echo "  - Plugins recomendados do Claude Code: secao Indicacoes no README do semente."
    echo ""
}

# ─── Comando: update ─────────────────────────────────────────────────────────

cmd_update() {
    if [ ! -d "$SEMENTE_ROOT/.git" ]; then
        err "Instalacao sem repositorio git em: $SEMENTE_ROOT"
        warn "Reinstale com o install.sh para habilitar o update."
        return 1
    fi
    log "Atualizando o semente em: $SEMENTE_ROOT"
    if git -C "$SEMENTE_ROOT" pull --ff-only; then
        log "Semente atualizado."
    else
        warn "Nao foi possivel atualizar (mudancas locais ou sem rede?)."
        return 1
    fi
}

# ─── Comando: config ─────────────────────────────────────────────────────────

cmd_config() {
    load_defaults
    if [ -n "$DEFAULTS_FILE" ]; then
        log "Defaults atuais carregados de: $DEFAULTS_FILE"
    else
        log "Nenhum semente.defaults encontrado; criando um novo."
    fi
    log "Preencha os defaults pessoais (Enter mantem o valor atual):"
    echo ""

    local m e d emp g target
    m=$(ask "Mantenedor (nome)" "$MAINTAINER_DEFAULT")
    e=$(ask "Email do mantenedor" "$MAINTAINER_EMAIL_DEFAULT")
    d=$(ask "Dominio do GitLab interno (ex: gitlab.empresa.com.br)" "$GITLAB_DOMAIN")
    emp=$(ask "Empresa (titular de licenca)" "$GITLAB_EMPRESA")
    g=$(ask "Exemplo de grupo GitLab (ex: grupo/projetos)" "$GITLAB_GROUP_EXAMPLE")

    target="$HOME/.config/semente/semente.defaults"
    mkdir -p "$(dirname "$target")"
    cat > "$target" <<EOF
# Defaults pessoais do semente (gerado por: semente config)
MAINTAINER_DEFAULT="$m"
MAINTAINER_EMAIL_DEFAULT="$e"
GITLAB_DOMAIN="$d"
GITLAB_EMPRESA="$emp"
GITLAB_GROUP_EXAMPLE="$g"
EOF
    echo ""
    log "Defaults gravados em: $target"
}

# ─── Comando: doctor ─────────────────────────────────────────────────────────

cmd_doctor() {
    log "Diagnostico da instalacao:"
    echo ""
    local critical=0 f

    if [ -d "$TEMPLATE_PATH" ]; then
        ok "Templates encontrados: $TEMPLATE_PATH"
        for f in "CLAUDE.md" "README.md" "specs/constitution.md" ".claude/rules"; do
            if [ -e "$TEMPLATE_PATH/$f" ]; then
                ok "templates/$f"
            else
                fail "templates/$f ausente"
                critical=1
            fi
        done
    else
        fail "Templates nao encontrados em: $TEMPLATE_PATH"
        critical=1
    fi

    if command -v git >/dev/null 2>&1; then
        ok "git disponivel"
    else
        fail "git nao encontrado no PATH"
        critical=1
    fi

    if command -v perl >/dev/null 2>&1; then
        ok "perl disponivel (substituicao de placeholders)"
    else
        fail "perl nao encontrado (o plantio depende dele)"
        critical=1
    fi

    load_defaults
    if [ -n "$DEFAULTS_FILE" ]; then
        ok "Defaults pessoais: $DEFAULTS_FILE"
    else
        aviso "Nenhum semente.defaults (opcional; crie com: semente config)"
    fi

    if command -v headroom >/dev/null 2>&1; then
        ok "headroom instalado (o wrapper scripts/dev-claude.sh vai usa-lo)"
    else
        aviso "headroom nao instalado (opcional; pip install \"headroom-ai[all]\")"
    fi

    if command -v semente >/dev/null 2>&1; then
        ok "alias 'semente' resolvido no PATH"
    else
        aviso "alias 'semente' nao encontrado no PATH (rode o install.sh)"
    fi

    echo ""
    if [ "$critical" -eq 0 ]; then
        log "Tudo pronto pra plantar."
    else
        err "Ha problemas criticos acima; corrija antes de plantar."
        return 1
    fi
}

# ─── Comando: help ───────────────────────────────────────────────────────────

cmd_help() {
    cat <<'EOF'
  Uso: semente [comando]

  Comandos:
    (nenhum)              Abre o menu interativo
    plantar | new | init  Planta a estrutura de projeto no diretorio atual
    update                Atualiza o semente (git pull na instalacao)
    config                Cria/edita os defaults pessoais (semente.defaults)
    doctor                Diagnostico da instalacao
    help                  Esta ajuda

  Variaveis de ambiente:
    SEMENTE_TEMPLATE_PATH     Caminho alternativo para os templates
    SEMENTE_DEFAULTS          Caminho alternativo para o semente.defaults

  Repositorio: https://github.com/dasilva95Ro/Semente
EOF
}

# ─── Menu principal ──────────────────────────────────────────────────────────

main_menu() {
    while true; do
        echo ""
        echo "  O que deseja fazer?"
        echo ""
        echo "  1) 🌱 Plantar projeto novo (neste diretorio)"
        echo "  2) 🔄 Atualizar o semente (git pull)"
        echo "  3) ⚙️  Configurar defaults pessoais"
        echo "  4) 🩺 Diagnostico (doctor)"
        echo "  5) ℹ️  Sobre / ajuda"
        echo "  0) Sair"
        echo ""
        local op=""
        read -rp "$(echo -e "${YELLOW}[semente]${NC} Opcao > ")" op || exit 0
        case "$op" in
            1) cmd_plantar; break ;;
            2) cmd_update || true ;;
            3) cmd_config ;;
            4) cmd_doctor || true ;;
            5) cmd_help ;;
            0|q|Q) log "Ate mais!"; break ;;
            *) warn "Opcao invalida." ;;
        esac
    done
}

# ─── Dispatch ────────────────────────────────────────────────────────────────

main() {
    print_banner
    case "${1:-}" in
        plantar|new|init)  cmd_plantar ;;
        update)            cmd_update ;;
        config)            cmd_config ;;
        doctor)            cmd_doctor ;;
        help|-h|--help)    cmd_help ;;
        "")                main_menu ;;
        *)
            err "Comando desconhecido: $1"
            cmd_help
            exit 1
            ;;
    esac
}

main "$@"
