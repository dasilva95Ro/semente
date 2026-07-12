#!/usr/bin/env bash
# scripts/dev-claude.sh
# Inicia o Claude Code com compressão de contexto via Headroom.
# Se o Headroom nao estiver instalado, cai de volta no "claude" puro.

if command -v headroom >/dev/null 2>&1; then
    echo "[dev-claude] Iniciando via Headroom (contexto comprimido)..."
    exec headroom wrap claude "$@"
else
    echo "[dev-claude] Headroom nao encontrado. Iniciando Claude Code padrao."
    echo "[dev-claude] Para habilitar compressao: pip install \"headroom-ai[all]\""
    exec claude "$@"
fi
