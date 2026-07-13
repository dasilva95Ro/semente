# semente.ps1
# Alias: semente
# "Planta" a estrutura base de um projeto novo:
# copia a pasta templates do semente para o diretorio atual
# e preenche os placeholders interativamente.

# ─── Resolucao do template path ─────────────────────────────────────────────
# Ordem de prioridade:
# 1. Variavel de ambiente SEMENTE_TEMPLATE_PATH (override explicito)
# 2. Relativo a localizacao deste script -> ..\..\templates
#    Funciona automaticamente se o repo semente foi clonado em
#    qualquer pasta, desde que a estrutura interna seja preservada.
# 3. Fallback: %LOCALAPPDATA%\semente\templates (dir do instalador)

$templateFromScript = Join-Path $PSScriptRoot "..\..\templates"

if ($env:SEMENTE_TEMPLATE_PATH) {
    $templatePath = $env:SEMENTE_TEMPLATE_PATH
} elseif (Test-Path $templateFromScript) {
    $templatePath = (Resolve-Path $templateFromScript).Path
} else {
    $templatePath = Join-Path $env:LOCALAPPDATA "semente\templates"
}

$ErrorActionPreference = "Stop"

# ─── Helpers ────────────────────────────────────────────────────────────────

function Write-Header {
    Write-Host ""
    Write-Host "[semente] ============================================" -ForegroundColor Green
    Write-Host "[semente]   Setup de projeto novo" -ForegroundColor Green
    Write-Host "[semente] ============================================" -ForegroundColor Green
    Write-Host ""
}

function Ask {
    param(
        [string]$Label,
        [string]$Default = ""
    )
    if ($Default -ne "") {
        $prompt = "[semente] ${Label} (Enter para usar: ${Default})"
    } else {
        $prompt = "[semente] ${Label}"
    }
    Write-Host $prompt -ForegroundColor Yellow -NoNewline
    Write-Host " > " -NoNewline
    $val = Read-Host
    if (($val -eq "") -and ($Default -ne "")) { return $Default }
    return $val
}

function Replace-InFile {
    param(
        [string]$FilePath,
        [hashtable]$Replacements
    )
    if (-not (Test-Path $FilePath)) { return }
    $content = Get-Content $FilePath -Raw -Encoding UTF8
    foreach ($key in $Replacements.Keys) {
        $content = $content.Replace($key, $Replacements[$key])
    }
    Set-Content $FilePath -Value $content -Encoding UTF8 -NoNewline
}

# ─── Presets de backend ─────────────────────────────────────────────────────
# PARIDADE: manter identico a aliases/linux/semente.sh (choose_backend)

function Select-Backend {
    Write-Host ""
    Write-Host "[semente] Backend do projeto:" -ForegroundColor Green
    Write-Host "  1) NestJS          5) Go"
    Write-Host "  2) Spring Boot     6) Ruby (Rails)"
    Write-Host "  3) FastAPI         7) R (Plumber)"
    Write-Host "  4) Express         8) Outro (digitar)"
    while ($true) {
        $choice = Ask "Escolha uma opcao (1-8)" "1"
        switch ($choice) {
            "1" { return @{
                    Name    = "NestJS + TypeORM"
                    Install = "pnpm install --frozen-lockfile"
                    Dev     = "pnpm run start:dev"
                    Build   = "pnpm run build"
                    Test    = "pnpm run test"
                    Migrate = "pnpm run db:migrate"
                    Seed    = "pnpm run db:seed" } }
            "2" { return @{
                    Name    = "Spring Boot + JPA"
                    Install = "mvn dependency:go-offline"
                    Dev     = "mvn spring-boot:run"
                    Build   = "mvn clean package"
                    Test    = "mvn test"
                    Migrate = "mvn flyway:migrate"
                    Seed    = "A DEFINIR" } }
            "3" { return @{
                    Name    = "FastAPI + SQLAlchemy"
                    Install = 'pip install -e ".[dev]"'
                    Dev     = "uvicorn app.main:app --reload"
                    Build   = "A DEFINIR"
                    Test    = "pytest"
                    Migrate = "alembic upgrade head"
                    Seed    = "A DEFINIR" } }
            "4" { return @{
                    Name    = "Express + Prisma"
                    Install = "pnpm install --frozen-lockfile"
                    Dev     = "pnpm run dev"
                    Build   = "pnpm run build"
                    Test    = "pnpm run test"
                    Migrate = "pnpm prisma migrate deploy"
                    Seed    = "pnpm prisma db seed" } }
            "5" { return @{
                    Name    = "Go + sqlc/GORM"
                    Install = "go mod download"
                    Dev     = "go run ./cmd/server"
                    Build   = "go build ./..."
                    Test    = "go test ./..."
                    Migrate = "migrate -path db/migrations up"
                    Seed    = "go run ./cmd/seed" } }
            "6" { return @{
                    Name    = "Ruby on Rails + ActiveRecord"
                    Install = "bundle install"
                    Dev     = "bin/rails server"
                    Build   = "A DEFINIR"
                    Test    = "bin/rails test"
                    Migrate = "bin/rails db:migrate"
                    Seed    = "bin/rails db:seed" } }
            "7" { return @{
                    Name    = "R + Plumber"
                    Install = "Rscript -e 'renv::restore()'"
                    Dev     = "Rscript plumber.R"
                    Build   = "A DEFINIR"
                    Test    = 'Rscript -e ''testthat::test_dir("tests")'''
                    Migrate = "A DEFINIR"
                    Seed    = "A DEFINIR" } }
            "8" {
                $name = ""
                while ($name -eq "") {
                    $name = Ask "Nome do backend/stack (ex: Elixir/Phoenix)"
                    if ($name -eq "") {
                        Write-Host "[semente] Nome do backend e obrigatorio." -ForegroundColor Red
                    }
                }
                return @{
                    Name    = $name
                    Install = "A DEFINIR"
                    Dev     = "A DEFINIR"
                    Build   = "A DEFINIR"
                    Test    = "A DEFINIR"
                    Migrate = "A DEFINIR"
                    Seed    = "A DEFINIR" }
            }
            default { Write-Host "[semente] Opcao invalida." -ForegroundColor Yellow }
        }
    }
}

# ─── Verificacoes iniciais ───────────────────────────────────────────────────

Write-Header

if (-not (Test-Path $templatePath)) {
    Write-Host "[semente] ERRO: Template nao encontrado em:" -ForegroundColor Red
    Write-Host "          $templatePath" -ForegroundColor Red
    Write-Host "[semente] Defina a variavel SEMENTE_TEMPLATE_PATH ou clone o" -ForegroundColor Yellow
    Write-Host "          repo semente em %LOCALAPPDATA%\semente" -ForegroundColor Yellow
    exit 1
}

if (Test-Path ".\CLAUDE.md") {
    Write-Host "[semente] AVISO: CLAUDE.md ja existe neste diretorio." -ForegroundColor Yellow
    Write-Host "[semente] Sobrescrever os arquivos existentes? (s/N) > " -ForegroundColor Yellow -NoNewline
    $confirm = Read-Host
    if ($confirm.ToUpper() -ne "S") {
        Write-Host "[semente] Operacao cancelada." -ForegroundColor Yellow
        exit 0
    }
}

# ─── Defaults locais (pessoais/corporativos, fora do repo publico) ───────────
# Carrega o primeiro arquivo encontrado. Formato: CHAVE="valor".
# Precedencia: $SEMENTE_DEFAULTS > %APPDATA%\semente\semente.defaults > repo-local.

$maintainerDefault      = ""
$maintainerEmailDefault = ""
$gitlabDomain           = ""
$gitlabEmpresa          = ""
$gitlabGroupExample     = ""

$defaultsCandidates = @(
    $env:SEMENTE_DEFAULTS,
    (Join-Path $env:APPDATA "semente\semente.defaults"),
    (Join-Path $PSScriptRoot "..\semente.defaults")
)
foreach ($f in $defaultsCandidates) {
    if ($f -and (Test-Path $f)) {
        foreach ($line in (Get-Content $f)) {
            $t = $line.Trim()
            if ($t -eq "" -or $t.StartsWith("#")) { continue }
            $idx = $t.IndexOf("=")
            if ($idx -lt 1) { continue }
            $key = $t.Substring(0, $idx).Trim()
            $val = $t.Substring($idx + 1).Trim().Trim('"')
            switch ($key) {
                "MAINTAINER_DEFAULT"       { $maintainerDefault = $val }
                "MAINTAINER_EMAIL_DEFAULT" { $maintainerEmailDefault = $val }
                "GITLAB_DOMAIN"            { $gitlabDomain = $val }
                "GITLAB_EMPRESA"           { $gitlabEmpresa = $val }
                "GITLAB_GROUP_EXAMPLE"     { $gitlabGroupExample = $val }
            }
        }
        Write-Host "[semente] Defaults locais carregados de: $f" -ForegroundColor Green
        break
    }
}

# ─── Coleta de informacoes ───────────────────────────────────────────────────

Write-Host "[semente] Preencha as informacoes do projeto:" -ForegroundColor Green
Write-Host ""

$projectName = ""
while ($projectName -eq "") {
    $projectName = Ask "Nome do projeto (ex: FIIWatch)"
    if ($projectName -eq "") {
        Write-Host "[semente] Nome do projeto e obrigatorio." -ForegroundColor Red
    }
}

$slugSugerido  = $projectName.ToLower() -replace "\s+", "-"
$projectSlug   = Ask "Slug / path base" $slugSugerido
$description   = Ask "Descricao curta do projeto" "A DEFINIR"
$backendPreset = Select-Backend
$backend       = $backendPreset.Name

Write-Host ""
Write-Host "[semente] Onde este projeto vai ficar hospedado?" -ForegroundColor Green
Write-Host "  1) GitHub"
Write-Host "  2) GitLab (interno/self-hosted)"
Write-Host "  3) Outro    (informar manualmente)"
$platformChoice = Ask "Escolha uma opcao (1/2/3)" "1"

switch ($platformChoice) {
    "2" {
        $platform = "GitLab"
        $gitDomain = Ask "Dominio do GitLab (ex: gitlab.empresa.com.br)" $gitlabDomain
        $empresaDefault = $gitlabEmpresa
        $groupExample = if ($gitlabGroupExample -ne "") { $gitlabGroupExample } else { "grupo/projetos" }
    }
    "3" {
        $platform = Ask "Plataforma (GitHub/GitLab)" "GitHub"
        $gitDomain = Ask "Dominio (ex: github.com, gitlab.empresa.com.br)" "github.com"
        $empresaDefault = ""
        $groupExample = "organizacao/projeto"
    }
    default {
        $platform = "GitHub"
        $gitDomain = "github.com"
        $empresaDefault = "Pessoal"
        $groupExample = "seu-usuario"
    }
}

$gitGroup = Ask "Organizacao/Grupo (ex: ${groupExample})"
$empresa  = Ask "Titular da licenca (empresa ou nome)" $empresaDefault

$devDefault    = "A DEFINIR"
$hmlDefault    = "A DEFINIR"
$prodDefault   = "A DEFINIR"

$urlDev        = Ask "URL de DEV  (ex: http://dev.servidor.com.br/${projectSlug})" $devDefault
$urlHml        = Ask "URL de HML  (ex: http://hml.servidor.com.br/${projectSlug})" $hmlDefault
$urlProd       = Ask "URL de PROD (ex: https://app.servidor.com.br/${projectSlug})" $prodDefault
$maintainer    = Ask "Mantenedor (nome)" $maintainerDefault

$email = ""
while ($email -eq "") {
    $email = Ask "Email do mantenedor (obrigatorio)" $maintainerEmailDefault
    if ($email -eq "") {
        Write-Host "[semente] Email e obrigatorio." -ForegroundColor Red
    }
}

$today = Get-Date -Format "yyyy-MM-dd"

# ─── Valores derivados conforme a plataforma ─────────────────────────────────

if ($platform -eq "GitHub") {
    $gitCloneUrl       = "git@${gitDomain}:${gitGroup}/${projectSlug}.git"
    $pipelineBadgeUrl  = "https://${gitDomain}/${gitGroup}/${projectSlug}/actions/workflows/ci.yml/badge.svg"
    $pipelineLinkUrl   = "https://${gitDomain}/${gitGroup}/${projectSlug}/actions"
    $ciPlatformLabel   = "GitHub Actions"
    $ciConfigFile      = ".github/workflows/ci.yml"
    $mrOrPr            = "Pull Request"
    $gitAccessLine     = "Acesso a conta no GitHub (``${gitDomain}``)"
} else {
    $gitCloneUrl       = "git@${gitDomain}:${gitGroup}/${projectSlug}.git"
    $pipelineBadgeUrl  = "https://${gitDomain}/${gitGroup}/${projectSlug}/badges/main/pipeline.svg"
    $pipelineLinkUrl   = "https://${gitDomain}/${gitGroup}/${projectSlug}/-/pipelines"
    $ciPlatformLabel   = "GitLab CI"
    $ciConfigFile      = ".gitlab-ci.yml"
    $mrOrPr            = "Merge Request"
    $gitAccessLine     = "Acesso ao GitLab (``${gitDomain}``)"
}

if ($empresa -ne "") {
    $licencaTexto = "Proprietária, ${empresa}. Uso interno."
} else {
    $licencaTexto = "Definir licença (ex.: MIT, Apache 2.0) antes da publicação."
}

# ─── Copia do template ───────────────────────────────────────────────────────

Write-Host ""
Write-Host "[semente] Plantando a estrutura do projeto..." -ForegroundColor Green

$items = Get-ChildItem -Path $templatePath -Force
foreach ($item in $items) {
    if ($item.Name -eq ".git") { continue }
    $dest = Join-Path "." $item.Name
    if (Test-Path $dest) {
        Remove-Item -Path $dest -Recurse -Force
    }
    Copy-Item -Path $item.FullName -Destination $dest -Recurse -Force
}

# ─── Substituicao de placeholders ───────────────────────────────────────────

Write-Host "[semente] Preenchendo placeholders..." -ForegroundColor Green

$replacements = @{
    "[NOME_DO_PROJETO]"              = $projectName
    "[nome-app]"                     = $projectSlug
    "[projeto]"                      = $projectSlug
    "[CONFIRMAR_URL_DEV]"            = $urlDev
    "[CONFIRMAR_URL_HML]"            = $urlHml
    "[CONFIRMAR_URL_PROD]"           = $urlProd
    "[URL_DEV]"                      = $urlDev
    "[URL_HML]"                      = $urlHml
    "[URL_PROD]"                     = $urlProd
    "[BACKEND]"                      = $backend
    "[BACKEND_INSTALL_CMD]"          = $backendPreset.Install
    "[BACKEND_DEV_CMD]"              = $backendPreset.Dev
    "[BACKEND_BUILD_CMD]"            = $backendPreset.Build
    "[BACKEND_TEST_CMD]"             = $backendPreset.Test
    "[BACKEND_MIGRATE_CMD]"          = $backendPreset.Migrate
    "[BACKEND_SEED_CMD]"             = $backendPreset.Seed
    "[PIPELINE_BADGE_URL]"           = $pipelineBadgeUrl
    "[PIPELINE_LINK_URL]"            = $pipelineLinkUrl
    "[CI_PLATFORM_LABEL]"            = $ciPlatformLabel
    "[CI_CONFIG_FILE]"               = $ciConfigFile
    "[GIT_CLONE_URL]"                = $gitCloneUrl
    "[GIT_ACCESS_LINE]"              = $gitAccessLine
    "[MR_OR_PR]"                     = $mrOrPr
    "[LICENCA_TEXTO]"                = $licencaTexto
    "[NOME_MANTENEDOR]"              = $maintainer
    "[EMAIL_MANTENEDOR]"             = $email
    "[DESCRICAO_CURTA]"              = $description
    "[DESCRICAO_DETALHADA]"          = $description
    "YYYY-MM-DD"                     = $today
}

$filesToProcess = @(
    ".\CLAUDE.md",
    ".\README.md",
    ".\CHANGELOG.md",
    ".\AGENTS.md",
    ".\specs\constitution.md",
    ".\.claude\rules\deploy.md",
    ".\.claude\rules\database.md"
)

foreach ($file in $filesToProcess) {
    Replace-InFile -FilePath $file -Replacements $replacements
}

# ─── Inicializa git se necessario ────────────────────────────────────────────

if (-not (Test-Path ".\.git")) {
    Write-Host "[semente] Inicializando repositorio git..." -ForegroundColor Green
    git init | Out-Null
    git checkout -b develop 2>$null | Out-Null
}

# ─── Headroom (compressao de contexto) ───────────────────────────────────────
# Habilitado por padrao. Desativar com: $env:SEMENTE_DISABLE_HEADROOM = "1"

if ($env:SEMENTE_DISABLE_HEADROOM -ne "1") {
    if (Get-Command headroom -ErrorAction SilentlyContinue) {
        Write-Host "[semente] Headroom ja instalado - wrapper .\scripts\dev-claude.ps1 pronto pra uso." -ForegroundColor Green
    } else {
        Write-Host "[semente] Tentando instalar Headroom (compressao de contexto)..." -ForegroundColor Green
        if (Get-Command pip -ErrorAction SilentlyContinue) {
            try {
                pip install "headroom-ai[all]" --quiet
                Write-Host "[semente] Headroom instalado com sucesso." -ForegroundColor Green
            } catch {
                Write-Host "[semente] Nao foi possivel instalar o Headroom automaticamente." -ForegroundColor Yellow
                Write-Host "[semente] Instale manualmente: pip install ""headroom-ai[all]""" -ForegroundColor Yellow
            }
        } else {
            Write-Host "[semente] pip nao encontrado. Instale o Headroom manualmente se quiser usa-lo." -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "[semente] Headroom desativado (SEMENTE_DISABLE_HEADROOM=1)." -ForegroundColor Yellow
}

# ─── Resumo final ────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "[semente] ============================================" -ForegroundColor Green
Write-Host "[semente]   Projeto plantado com sucesso!" -ForegroundColor Green
Write-Host "[semente] ============================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Projeto   : ${projectName}" -ForegroundColor White
Write-Host "  Path base : /${projectSlug}/" -ForegroundColor White
Write-Host "  Backend   : ${backend}" -ForegroundColor White
Write-Host "  Plataforma: ${platform} (${gitDomain})" -ForegroundColor White
Write-Host "  Mantenedor: ${maintainer} <${email}>" -ForegroundColor White
Write-Host "  DEV       : ${urlDev}" -ForegroundColor White
Write-Host "  HML       : ${urlHml}" -ForegroundColor White
Write-Host "  PROD      : ${urlProd}" -ForegroundColor White
Write-Host ""
Write-Host "[semente] Proximos passos:" -ForegroundColor Cyan
Write-Host "  1. Revise o CLAUDE.md e ajuste o que faltar" -ForegroundColor White
Write-Host "  2. Revise o README.md (estrutura de pastas, stack)" -ForegroundColor White
Write-Host "  3. Crie o .env a partir do .env.example" -ForegroundColor White
Write-Host "  4. Abra o Claude Code: .\scripts\dev-claude.ps1 (ou apenas: claude)" -ForegroundColor White
Write-Host ""
