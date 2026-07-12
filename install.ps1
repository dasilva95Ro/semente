# install.ps1
# Instalador one-liner do semente (Windows).
#
# Uso:
#   irm https://raw.githubusercontent.com/dasilva95Ro/semente/main/install.ps1 | iex
#
# O que faz (idempotente):
#   1. Clona (ou atualiza) o repo semente em %LOCALAPPDATA%\semente
#   2. Instala global\CLAUDE.md em %USERPROFILE%\.claude\CLAUDE.md (backup se ja existir)
#   3. Adiciona ...\semente\aliases\windows ao PATH do usuario
#   4. Libera execucao de scripts (Set-ExecutionPolicy RemoteSigned, escopo do usuario)
#   5. Faz uma checagem final e informa o que deu certo / o que ajustar a mao
#
# Overrides (variaveis de ambiente):
#   SEMENTE_REPO_URL  - URL do repo git (default: GitHub dasilva95Ro/semente)
#   SEMENTE_HOME      - diretorio de instalacao (default: %LOCALAPPDATA%\semente)
#   SEMENTE_FORCE=1   - em conflito, substitui arquivos existentes (com backup) sem perguntar

$ErrorActionPreference = "Stop"

$repoUrl     = if ($env:SEMENTE_REPO_URL) { $env:SEMENTE_REPO_URL } else { "https://github.com/dasilva95Ro/semente.git" }
$sementeHome = if ($env:SEMENTE_HOME)     { $env:SEMENTE_HOME }     else { Join-Path $env:LOCALAPPDATA "semente" }
$claudeDir   = Join-Path $env:USERPROFILE ".claude"
$aliasesDir  = Join-Path $sementeHome "aliases\windows"
$backupDir   = [Environment]::GetFolderPath('MyDocuments')   # backups na pasta Documentos

function Log  ($m) { Write-Host "[install] $m" -ForegroundColor Green }
function Warn ($m) { Write-Host "[install] $m" -ForegroundColor Yellow }
function Fail ($m) { Write-Host "[install] $m" -ForegroundColor Red; exit 1 }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Fail "git nao encontrado. Instale o Git para Windows e tente de novo."
}

# ─── Helper: instala um arquivo tratando conflito (backup + escolha do usuario) ─
function Install-FileWithConflict {
    param([string]$Src, [string]$Dest, [string]$Label)

    if (-not (Test-Path $Dest)) {
        $destDir = Split-Path $Dest -Parent
        if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
        Copy-Item $Src $Dest -Force
        Log "$Label instalado em $Dest"
        return
    }

    if ((Get-FileHash $Src).Hash -eq (Get-FileHash $Dest).Hash) {
        Log "$Label ja esta atualizado - nada a fazer."
        return
    }

    $choice = "n"
    if ($env:SEMENTE_FORCE -eq "1") {
        $choice = "s"
    } elseif ([Environment]::UserInteractive) {
        Warn "Ja existe um $Label em: $Dest"
        Write-Host "[install] Substituir pelo do semente (faco backup do seu antes)? (s/N) > " -ForegroundColor Yellow -NoNewline
        $choice = Read-Host
    } else {
        Warn "Ja existe um $Label em $Dest e a sessao nao e interativa."
        Warn "Mantendo o seu arquivo. Para substituir: rode de novo com `$env:SEMENTE_FORCE='1'."
        return
    }

    if ($choice -match '^[sS]$') {
        if (-not (Test-Path $backupDir)) { New-Item -ItemType Directory -Path $backupDir -Force | Out-Null }
        $stamp  = Get-Date -Format "yyyyMMdd-HHmmss"
        $backup = Join-Path $backupDir ("{0}.backup-{1}" -f (Split-Path $Dest -Leaf), $stamp)
        Copy-Item $Dest $backup -Force
        Log "Backup do seu $Label salvo em: $backup"
        Copy-Item $Src $Dest -Force
        Log "$Label substituido pelo do semente."
    } else {
        Log "Mantido o seu $Label (nao sobrescrito)."
    }
}

# ─── 1. Clonar / atualizar ────────────────────────────────────────────────────
if (Test-Path (Join-Path $sementeHome ".git")) {
    Log "Atualizando semente em $sementeHome ..."
    try { git -C $sementeHome pull --ff-only --quiet } catch { Warn "Nao foi possivel atualizar (seguindo com a versao local)." }
} else {
    Log "Clonando semente em $sementeHome ..."
    $parent = Split-Path $sementeHome -Parent
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    git clone --quiet $repoUrl $sementeHome
}

# ─── 2. CLAUDE.md global (com tratamento de conflito) ─────────────────────────
Install-FileWithConflict -Src (Join-Path $sementeHome "global\CLAUDE.md") -Dest (Join-Path $claudeDir "CLAUDE.md") -Label "CLAUDE.md global"

# ─── 3. PATH do usuario ───────────────────────────────────────────────────────
$pathPersisted = $false
$userPath = [Environment]::GetEnvironmentVariable("PATH", "User")
if ($userPath -like "*$aliasesDir*") {
    $pathPersisted = $true
    Log "PATH do usuario ja contem: $aliasesDir"
} else {
    try {
        $newPath = if ([string]::IsNullOrEmpty($userPath)) { $aliasesDir } else { "$userPath;$aliasesDir" }
        [Environment]::SetEnvironmentVariable("PATH", $newPath, "User")
        $pathPersisted = $true
        Log "Adicionei ao PATH do usuario: $aliasesDir"
        Warn "Abra um novo terminal para o PATH atualizado valer."
    } catch {
        Warn "Nao foi possivel escrever no PATH do usuario automaticamente."
    }
}

# ─── 4. Execution policy ──────────────────────────────────────────────────────
$policyOk = $true
try {
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    Log "ExecutionPolicy do usuario ajustada para RemoteSigned."
} catch {
    $policyOk = $false
    Warn "Nao foi possivel ajustar a ExecutionPolicy automaticamente."
}

# ─── 5. Checagem final ────────────────────────────────────────────────────────
Write-Host ""
Log "===== Checagem da instalacao ====="
$fail = $false
function Check($label, $ok) {
    if ($ok) { Write-Host "  [ OK ] $label" -ForegroundColor Green }
    else     { Write-Host "  [FALHA] $label" -ForegroundColor Red; $script:fail = $true }
}
Check "Repo clonado em $sementeHome"                (Test-Path (Join-Path $sementeHome 'project-template'))
Check "CLAUDE.md global em $claudeDir"              (Test-Path (Join-Path $claudeDir 'CLAUDE.md'))
Check "PATH do usuario contem aliases\windows"      $pathPersisted
Check "ExecutionPolicy liberada (RemoteSigned)"     $policyOk

Write-Host ""
if (-not $pathPersisted) {
    Warn "Adicione manualmente ao PATH do usuario (Painel > Variaveis de Ambiente > PATH):"
    Warn "    $aliasesDir"
}
if (-not $policyOk) {
    Warn "Rode manualmente: Set-ExecutionPolicy RemoteSigned -Scope CurrentUser"
}

if (-not $fail) {
    Log "Instalacao concluida com sucesso. Abra um novo terminal e teste com:  semente"
} else {
    Write-Host "[install] Instalacao concluiu com pendencias - veja os itens [FALHA] acima." -ForegroundColor Red
    exit 1
}
