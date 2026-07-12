#!/usr/bin/env bash
# install.sh
# Instalador one-liner do semente (Linux/macOS).
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/dasilva95Ro/semente/main/install.sh | bash
#
# O que faz (idempotente):
#   1. Clona (ou atualiza) o repo semente em ~/.local/share/semente
#   2. Instala global/CLAUDE.md em ~/.claude/CLAUDE.md (com backup se ja existir)
#   3. Cria symlink 'semente' em ~/.local/bin apontando pro script do repo
#   4. Garante ~/.local/bin no PATH do usuario (~/.profile + rc do shell)
#   5. Faz uma checagem final e informa o que deu certo / o que ajustar a mao
#
# Overrides (variaveis de ambiente):
#   SEMENTE_REPO_URL  - URL do repo git (default: GitHub dasilva95Ro/semente)
#   SEMENTE_HOME      - diretorio de instalacao (default: ~/.local/share/semente)
#   SEMENTE_FORCE=1   - em conflito, substitui arquivos existentes (com backup) sem perguntar

set -euo pipefail

REPO_URL="${SEMENTE_REPO_URL:-https://github.com/dasilva95Ro/semente.git}"
SEMENTE_HOME="${SEMENTE_HOME:-$HOME/.local/share/semente}"
BIN_DIR="$HOME/.local/bin"
CLAUDE_DIR="$HOME/.claude"
BACKUP_DIR="$HOME"                       # backups de config do usuario vao pra raiz do HOME
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; CYAN='\033[0;36m'; NC='\033[0m'
log()  { echo -e "${GREEN}[install]${NC} $1"; }
warn() { echo -e "${YELLOW}[install]${NC} $1"; }
err()  { echo -e "${RED}[install]${NC} $1"; }

command -v git >/dev/null 2>&1 || { err "git nao encontrado. Instale o git e tente de novo."; exit 1; }

# ─── Helper: instala um arquivo tratando conflito (backup + escolha do usuario) ─
# Uso: install_file <origem> <destino> <label>
# - Se destino nao existe: copia.
# - Se destino existe e e identico: nada a fazer (idempotente).
# - Se destino existe e difere: pergunta (via /dev/tty). "s" faz backup do arquivo
#   do usuario em $BACKUP_DIR e substitui; qualquer outra coisa mantem o do usuario.
# - Sessao nao-interativa (sem /dev/tty): mantem o do usuario, a menos que SEMENTE_FORCE=1.
install_file() {
    local src="$1" dest="$2" label="$3"

    if [ ! -f "$dest" ]; then
        mkdir -p "$(dirname "$dest")"
        cp "$src" "$dest"
        log "$label instalado em $dest"
        return 0
    fi

    if cmp -s "$src" "$dest"; then
        log "$label ja esta atualizado, nada a fazer."
        return 0
    fi

    local choice="n"
    if [ "${SEMENTE_FORCE:-0}" = "1" ]; then
        choice="s"
    elif [ -r /dev/tty ]; then
        warn "Ja existe um $label em: $dest"
        printf "%b" "${YELLOW}[install]${NC} Substituir pelo do semente (faco backup do seu antes)? (s/N) > "
        read -r choice < /dev/tty || choice="n"
    else
        warn "Ja existe um $label em $dest e a sessao nao e interativa."
        warn "Mantendo o seu arquivo. Para substituir: rode de novo com SEMENTE_FORCE=1."
        return 0
    fi

    if [[ "$choice" =~ ^[sS]$ ]]; then
        mkdir -p "$BACKUP_DIR"
        local backup="$BACKUP_DIR/$(basename "$dest").backup-$(date +%Y%m%d-%H%M%S)"
        cp "$dest" "$backup"
        log "Backup do seu $label salvo em: $backup"
        cp "$src" "$dest"
        log "$label substituido pelo do semente."
    else
        log "Mantido o seu $label (nao sobrescrito)."
    fi
}

# ─── 1. Clonar / atualizar ────────────────────────────────────────────────────
if [ -d "$SEMENTE_HOME/.git" ]; then
    log "Atualizando semente em $SEMENTE_HOME ..."
    git -C "$SEMENTE_HOME" pull --ff-only --quiet || warn "Nao foi possivel atualizar (seguindo com a versao local)."
else
    log "Clonando semente em $SEMENTE_HOME ..."
    mkdir -p "$(dirname "$SEMENTE_HOME")"
    git clone --quiet "$REPO_URL" "$SEMENTE_HOME"
fi

# ─── 2. CLAUDE.md global (com tratamento de conflito) ─────────────────────────
install_file "$SEMENTE_HOME/global/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md" "CLAUDE.md global"

# ─── 3. Symlink do alias ──────────────────────────────────────────────────────
mkdir -p "$BIN_DIR"
chmod +x "$SEMENTE_HOME/aliases/linux/semente.sh"
ln -sf "$SEMENTE_HOME/aliases/linux/semente.sh" "$BIN_DIR/semente"
log "Alias 'semente' criado em $BIN_DIR/semente"

# ─── 4. PATH do usuario (~/.profile + rc do shell) ────────────────────────────
RC_FILES=("$HOME/.profile")
[ -f "$HOME/.bashrc" ] && RC_FILES+=("$HOME/.bashrc")
[ -f "$HOME/.zshrc" ]  && RC_FILES+=("$HOME/.zshrc")

PATH_PERSISTED=0
for rc in "${RC_FILES[@]}"; do
    if grep -qsF '.local/bin' "$rc" 2>/dev/null; then
        PATH_PERSISTED=1
    elif printf '\n# semente\n%s\n' "$PATH_LINE" >> "$rc" 2>/dev/null; then
        PATH_PERSISTED=1
        log "PATH atualizado em $rc"
    fi
done

case ":$PATH:" in *":$BIN_DIR:"*) PATH_IN_SESSION=1 ;; *) PATH_IN_SESSION=0 ;; esac

# ─── 5. Checagem final ────────────────────────────────────────────────────────
echo ""
log "===== Checagem da instalacao ====="
FAIL=0
check() {  # check <descricao> <0=ok|1=falha>
    if [ "$2" -eq 0 ]; then echo -e "  ${GREEN}[ OK ]${NC} $1"; else echo -e "  ${RED}[FALHA]${NC} $1"; FAIL=1; fi
}
[ -d "$SEMENTE_HOME/project-template" ]; check "Repo clonado em $SEMENTE_HOME" $?
[ -f "$CLAUDE_DIR/CLAUDE.md" ];          check "CLAUDE.md global em $CLAUDE_DIR" $?
[ -x "$BIN_DIR/semente" ];               check "Alias 'semente' em $BIN_DIR" $?
[ "$PATH_PERSISTED" -eq 1 ];             check "PATH do usuario configurado (~/.profile / rc)" $?

echo ""
if [ "$PATH_PERSISTED" -ne 1 ]; then
    warn "Nao consegui escrever nos arquivos de perfil do shell."
    warn "Adicione esta linha manualmente ao seu ~/.profile (ou ~/.bashrc / ~/.zshrc):"
    warn "    $PATH_LINE"
elif [ "$PATH_IN_SESSION" -ne 1 ]; then
    warn "PATH configurado, mas ainda nao vale nesta sessao. Rode:  source ~/.profile"
fi

if [ "$FAIL" -eq 0 ]; then
    log "Instalacao concluida com sucesso. Teste com:  semente"
else
    err "Instalacao concluiu com pendencias. Veja os itens [FALHA] acima."
    exit 1
fi
