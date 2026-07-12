# scripts/dev-claude.ps1
# Inicia o Claude Code com compressao de contexto via Headroom.
# Se o Headroom nao estiver instalado, cai de volta no "claude" puro.

if (Get-Command headroom -ErrorAction SilentlyContinue) {
    Write-Host "[dev-claude] Iniciando via Headroom (contexto comprimido)..." -ForegroundColor Green
    headroom wrap claude @args
} else {
    Write-Host "[dev-claude] Headroom nao encontrado. Iniciando Claude Code padrao." -ForegroundColor Yellow
    Write-Host "[dev-claude] Para habilitar compressao: pip install `"headroom-ai[all]`"" -ForegroundColor Yellow
    claude @args
}
