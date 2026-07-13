# semente.ps1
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
# PARIDADE: manter comportamento identico a aliases/linux/semente.sh.

param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$CmdArgs
)

$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

# ─── Resolucao do template path ─────────────────────────────────────────────
# Ordem de prioridade:
# 1. Variavel de ambiente SEMENTE_TEMPLATE_PATH (override explicito)
# 2. Relativo a localizacao deste script -> ..\..\templates
# 3. Fallback: %LOCALAPPDATA%\semente\templates (dir do instalador)

$sementeRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$templateFromScript = Join-Path $sementeRoot "templates"

if ($env:SEMENTE_TEMPLATE_PATH) {
    $templatePath = $env:SEMENTE_TEMPLATE_PATH
} elseif (Test-Path $templateFromScript) {
    $templatePath = $templateFromScript
} else {
    $templatePath = Join-Path $env:LOCALAPPDATA "semente\templates"
}

# ─── Helpers ────────────────────────────────────────────────────────────────

function Write-Log  { param([string]$Msg) Write-Host "[semente] $Msg" -ForegroundColor Green }
function Write-Warn { param([string]$Msg) Write-Host "[semente] $Msg" -ForegroundColor Yellow }
function Write-Err  { param([string]$Msg) Write-Host "[semente] $Msg" -ForegroundColor Red }
function Write-Ok   { param([string]$Msg) Write-Host "  [ OK ] $Msg" -ForegroundColor Green }
function Write-Fail { param([string]$Msg) Write-Host "  [FALHA] $Msg" -ForegroundColor Red }
function Write-Avi  { param([string]$Msg) Write-Host "  [AVISO] $Msg" -ForegroundColor Yellow }

function Show-Banner {
    Write-Host ""
    Write-Host "  S E M E N T E" -ForegroundColor Green
    Write-Host "  ----------------------------------------" -ForegroundColor Green
}

function Show-Step {
    param([string]$Num, [string]$Title)
    Write-Host ""
    Write-Host "-- Etapa ${Num}: ${Title} --" -ForegroundColor Cyan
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

function Update-FileContent {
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

# ─── Defaults locais (pessoais/corporativos, fora do repo publico) ───────────
# Carrega o primeiro arquivo encontrado. Formato: CHAVE="valor".
# Precedencia: $SEMENTE_DEFAULTS > %APPDATA%\semente\semente.defaults > repo-local.

$script:MaintainerDefault      = ""
$script:MaintainerEmailDefault = ""
$script:GitlabDomain           = ""
$script:GitlabEmpresa          = ""
$script:GitlabGroupExample     = ""
$script:DefaultsFile           = ""

function Import-Defaults {
    $candidates = @(
        $env:SEMENTE_DEFAULTS,
        (Join-Path $env:APPDATA "semente\semente.defaults"),
        (Join-Path $PSScriptRoot "..\semente.defaults")
    )
    foreach ($f in $candidates) {
        if ($f -and (Test-Path $f)) {
            foreach ($line in (Get-Content $f)) {
                $t = $line.Trim()
                if ($t -eq "" -or $t.StartsWith("#")) { continue }
                $idx = $t.IndexOf("=")
                if ($idx -lt 1) { continue }
                $key = $t.Substring(0, $idx).Trim()
                $val = $t.Substring($idx + 1).Trim().Trim('"')
                switch ($key) {
                    "MAINTAINER_DEFAULT"       { $script:MaintainerDefault = $val }
                    "MAINTAINER_EMAIL_DEFAULT" { $script:MaintainerEmailDefault = $val }
                    "GITLAB_DOMAIN"            { $script:GitlabDomain = $val }
                    "GITLAB_EMPRESA"           { $script:GitlabEmpresa = $val }
                    "GITLAB_GROUP_EXAMPLE"     { $script:GitlabGroupExample = $val }
                }
            }
            $script:DefaultsFile = $f
            break
        }
    }
}

# ─── Stack do projeto ───────────────────────────────────────────────────────
# PARIDADE: manter identico a aliases/linux/semente.sh (choose_stack)

function Select-Stack {
    Write-Host ""
    Write-Log "Tipo de projeto:"
    Write-Host "  1) Fullstack (frontend + backend)"
    Write-Host "  2) Somente frontend"
    Write-Host "  3) Somente backend"
    $choice = Ask "Escolha uma opcao (1-3)" "1"
    switch ($choice) {
        "2" { return @{
                Frontend = "Vite + React + TypeScript"
                Backend  = @{
                    Name    = "N/A (projeto somente frontend)"
                    Install = "N/A"
                    Dev     = "N/A"
                    Build   = "N/A"
                    Test    = "N/A"
                    Migrate = "N/A"
                    Seed    = "N/A" } } }
        "3" { return @{
                Frontend = "N/A (projeto somente backend)"
                Backend  = (Select-Backend) } }
        default { return @{
                Frontend = "Vite + React + TypeScript"
                Backend  = (Select-Backend) } }
    }
}

# ─── Presets de backend ─────────────────────────────────────────────────────
# PARIDADE: manter identico a aliases/linux/semente.sh (choose_backend)

function Select-Backend {
    Write-Host ""
    Write-Log "Backend do projeto:"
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
                    if ($name -eq "") { Write-Err "Nome do backend e obrigatorio." }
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
            default { Write-Warn "Opcao invalida." }
        }
    }
}

# ─── Comando: plantar ────────────────────────────────────────────────────────

function Invoke-Plantar {
    Write-Log "Plantio de projeto novo em: $(Get-Location)"

    if (-not (Test-Path $templatePath)) {
        Write-Err "ERRO: Template nao encontrado em:"
        Write-Err "      $templatePath"
        Write-Warn "Defina a variavel SEMENTE_TEMPLATE_PATH ou clone o"
        Write-Warn "repo semente em %LOCALAPPDATA%\semente"
        exit 1
    }

    if (Test-Path ".\CLAUDE.md") {
        Write-Warn "AVISO: CLAUDE.md ja existe neste diretorio."
        $confirm = Ask "Sobrescrever os arquivos existentes? (s/N)" "N"
        if ($confirm.ToUpper() -ne "S") {
            Write-Warn "Operacao cancelada."
            exit 0
        }
    }

    Import-Defaults
    if ($script:DefaultsFile -ne "") {
        Write-Log "Defaults locais carregados de: $($script:DefaultsFile)"
    }

    # ─── Etapa 1/5: Projeto ──────────────────────────────────────────────────

    Show-Step "1/5" "Projeto"

    $projectName = ""
    while ($projectName -eq "") {
        $projectName = Ask "Nome do projeto (ex: FIIWatch)"
        if ($projectName -eq "") {
            Write-Err "Nome do projeto e obrigatorio."
        }
    }

    $slugSugerido = $projectName.ToLower() -replace "\s+", "-"
    $projectSlug  = Ask "Slug / path base" $slugSugerido
    $description  = Ask "Descricao curta do projeto" "A DEFINIR"

    # ─── Etapa 2/5: Stack ────────────────────────────────────────────────────

    Show-Step "2/5" "Stack"
    $stack         = Select-Stack
    $frontend      = $stack.Frontend
    $backendPreset = $stack.Backend
    $backend       = $backendPreset.Name

    # ─── Etapa 3/5: Git / hospedagem ─────────────────────────────────────────

    Show-Step "3/5" "Git / hospedagem"

    Write-Host ""
    Write-Log "Onde este projeto vai ficar hospedado?"
    Write-Host "  1) GitHub"
    Write-Host "  2) GitLab (gitlab.com)"
    Write-Host "  3) GitLab self-hosted (dominio proprio)"
    Write-Host "  4) Outro    (informar manualmente)"
    $platformChoice = Ask "Escolha uma opcao (1-4)" "1"

    switch ($platformChoice) {
        "2" {
            $platform = "GitLab"
            $gitDomain = "gitlab.com"
            $empresaDefault = "Pessoal"
            $groupExample = "seu-usuario"
        }
        "3" {
            $platform = "GitLab"
            $gitDomain = Ask "Dominio do GitLab self-hosted (ex: gitlab.empresa.com.br)" $script:GitlabDomain
            $empresaDefault = $script:GitlabEmpresa
            $groupExample = if ($script:GitlabGroupExample -ne "") { $script:GitlabGroupExample } else { "grupo/projetos" }
        }
        "4" {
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

    # ─── Etapa 4/5: URLs por ambiente ────────────────────────────────────────

    Show-Step "4/5" "URLs por ambiente"

    $urlDev  = Ask "URL de DEV  (ex: http://dev.servidor.com.br/${projectSlug})" "A DEFINIR"
    $urlHml  = Ask "URL de HML  (ex: http://hml.servidor.com.br/${projectSlug})" "A DEFINIR"
    $urlProd = Ask "URL de PROD (ex: https://app.servidor.com.br/${projectSlug})" "A DEFINIR"

    # ─── Etapa 5/5: Mantenedor ───────────────────────────────────────────────

    Show-Step "5/5" "Mantenedor"

    $maintainerFallback = if ($script:MaintainerDefault -ne "") { $script:MaintainerDefault } else { "A DEFINIR" }
    $emailFallback      = if ($script:MaintainerEmailDefault -ne "") { $script:MaintainerEmailDefault } else { "A DEFINIR" }
    $maintainer = Ask "Mantenedor (nome)" $maintainerFallback
    $email      = Ask "Email do mantenedor" $emailFallback

    $today = Get-Date -Format "yyyy-MM-dd"

    # ─── Valores derivados conforme a plataforma ─────────────────────────────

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

    # ─── Resumo + confirmacao antes de gravar ────────────────────────────────

    Write-Host ""
    Write-Log "Resumo do plantio:"
    Write-Host ""
    Write-Host "  Projeto   : ${projectName}" -ForegroundColor White
    Write-Host "  Descricao : ${description}" -ForegroundColor White
    Write-Host "  Path base : /${projectSlug}/" -ForegroundColor White
    Write-Host "  Frontend  : ${frontend}" -ForegroundColor White
    Write-Host "  Backend   : ${backend}" -ForegroundColor White
    Write-Host "  Plataforma: ${platform} (${gitDomain})" -ForegroundColor White
    Write-Host "  Mantenedor: ${maintainer} <${email}>" -ForegroundColor White
    Write-Host "  DEV       : ${urlDev}" -ForegroundColor White
    Write-Host "  HML       : ${urlHml}" -ForegroundColor White
    Write-Host "  PROD      : ${urlProd}" -ForegroundColor White
    Write-Host ""

    $confirmWrite = Ask "Confirmar e gravar os arquivos? (S/n)" "S"
    if ($confirmWrite.ToUpper() -eq "N") {
        Write-Warn "Operacao cancelada. Nenhum arquivo foi criado."
        return
    }

    # ─── Copia do template ───────────────────────────────────────────────────

    Write-Host ""
    Write-Log "Plantando a estrutura do projeto..."

    $items = Get-ChildItem -Path $templatePath -Force
    foreach ($item in $items) {
        if ($item.Name -eq ".git") { continue }
        $dest = Join-Path "." $item.Name
        if (Test-Path $dest) {
            Remove-Item -Path $dest -Recurse -Force
        }
        Copy-Item -Path $item.FullName -Destination $dest -Recurse -Force
    }

    # ─── Substituicao de placeholders ────────────────────────────────────────
    # PARIDADE: manter identico a aliases/linux/semente.sh (REPLACEMENTS)

    Write-Log "Preenchendo placeholders..."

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
        "[FRONTEND]"                     = $frontend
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
        Update-FileContent -FilePath $file -Replacements $replacements
    }

    # ─── Inicializa git se necessario ────────────────────────────────────────

    if (-not (Test-Path ".\.git")) {
        Write-Log "Inicializando repositorio git..."
        git init | Out-Null
        git checkout -b develop 2>$null | Out-Null
    }

    # ─── Encerramento ────────────────────────────────────────────────────────

    Write-Host ""
    Write-Host "[semente] ============================================" -ForegroundColor Green
    Write-Host "[semente]   Projeto plantado com sucesso!" -ForegroundColor Green
    Write-Host "[semente] ============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "[semente] Proximos passos:" -ForegroundColor Cyan
    Write-Host "  1. Revise o CLAUDE.md e ajuste o que faltar" -ForegroundColor White
    Write-Host "  2. Revise o README.md (estrutura de pastas, stack)" -ForegroundColor White
    Write-Host "  3. Crie o .env a partir do .env.example" -ForegroundColor White
    Write-Host "  4. Abra o Claude Code: .\scripts\dev-claude.ps1 (ou apenas: claude)" -ForegroundColor White
    Write-Host ""
    Write-Host "[semente] Sugestoes opcionais (instale depois, se quiser):" -ForegroundColor Cyan
    Write-Host "  - Headroom (compressao de contexto para agentes de IA):" -ForegroundColor White
    Write-Host "      pip install ""headroom-ai[all]""  |  https://github.com/headroomlabs-ai/headroom" -ForegroundColor White
    Write-Host "      O wrapper .\scripts\dev-claude.ps1 usa o Headroom automaticamente se instalado." -ForegroundColor White
    Write-Host "  - stop-slop (remove ""AI tells"" de textos gerados por IA):" -ForegroundColor White
    Write-Host "      https://github.com/hardikpandya/stop-slop" -ForegroundColor White
    Write-Host "  - Plugins recomendados do Claude Code: secao Indicacoes no README do semente." -ForegroundColor White
    Write-Host ""
}

# ─── Comando: update ─────────────────────────────────────────────────────────

function Invoke-Update {
    if (-not (Test-Path (Join-Path $sementeRoot ".git"))) {
        Write-Err "Instalacao sem repositorio git em: $sementeRoot"
        Write-Warn "Reinstale com o install.ps1 para habilitar o update."
        return $false
    }
    Write-Log "Atualizando o semente em: $sementeRoot"
    git -C $sementeRoot pull --ff-only | Out-Host
    if ($LASTEXITCODE -eq 0) {
        Write-Log "Semente atualizado."
        return $true
    } else {
        Write-Warn "Nao foi possivel atualizar (mudancas locais ou sem rede?)."
        return $false
    }
}

# ─── Comando: config ─────────────────────────────────────────────────────────

function Invoke-Config {
    Import-Defaults
    if ($script:DefaultsFile -ne "") {
        Write-Log "Defaults atuais carregados de: $($script:DefaultsFile)"
    } else {
        Write-Log "Nenhum semente.defaults encontrado; criando um novo."
    }
    Write-Log "Preencha os defaults pessoais (Enter mantem o valor atual):"
    Write-Host ""

    $m   = Ask "Mantenedor (nome)" $script:MaintainerDefault
    $e   = Ask "Email do mantenedor" $script:MaintainerEmailDefault
    $d   = Ask "Dominio do GitLab interno (ex: gitlab.empresa.com.br)" $script:GitlabDomain
    $emp = Ask "Empresa (titular de licenca)" $script:GitlabEmpresa
    $g   = Ask "Exemplo de grupo GitLab (ex: grupo/projetos)" $script:GitlabGroupExample

    $target = Join-Path $env:APPDATA "semente\semente.defaults"
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    $content = @(
        "# Defaults pessoais do semente (gerado por: semente config)",
        "MAINTAINER_DEFAULT=`"$m`"",
        "MAINTAINER_EMAIL_DEFAULT=`"$e`"",
        "GITLAB_DOMAIN=`"$d`"",
        "GITLAB_EMPRESA=`"$emp`"",
        "GITLAB_GROUP_EXAMPLE=`"$g`""
    ) -join "`n"
    Set-Content -Path $target -Value $content -Encoding UTF8
    Write-Host ""
    Write-Log "Defaults gravados em: $target"
}

# ─── Comando: doctor ─────────────────────────────────────────────────────────

function Invoke-Doctor {
    Write-Log "Diagnostico da instalacao:"
    Write-Host ""
    $critical = $false

    if (Test-Path $templatePath) {
        Write-Ok "Templates encontrados: $templatePath"
        foreach ($f in @("CLAUDE.md", "README.md", "specs\constitution.md", ".claude\rules")) {
            if (Test-Path (Join-Path $templatePath $f)) {
                Write-Ok "templates\$f"
            } else {
                Write-Fail "templates\$f ausente"
                $critical = $true
            }
        }
    } else {
        Write-Fail "Templates nao encontrados em: $templatePath"
        $critical = $true
    }

    if (Get-Command git -ErrorAction SilentlyContinue) {
        Write-Ok "git disponivel"
    } else {
        Write-Fail "git nao encontrado no PATH"
        $critical = $true
    }

    Import-Defaults
    if ($script:DefaultsFile -ne "") {
        Write-Ok "Defaults pessoais: $($script:DefaultsFile)"
    } else {
        Write-Avi "Nenhum semente.defaults (opcional; crie com: semente config)"
    }

    if (Get-Command headroom -ErrorAction SilentlyContinue) {
        Write-Ok "headroom instalado (o wrapper scripts\dev-claude.ps1 vai usa-lo)"
    } else {
        Write-Avi "headroom nao instalado (opcional; pip install ""headroom-ai[all]"")"
    }

    if (Get-Command semente -ErrorAction SilentlyContinue) {
        Write-Ok "alias 'semente' resolvido no PATH"
    } else {
        Write-Avi "alias 'semente' nao encontrado no PATH (rode o install.ps1)"
    }

    Write-Host ""
    if (-not $critical) {
        Write-Log "Tudo pronto pra plantar."
        return $true
    } else {
        Write-Err "Ha problemas criticos acima; corrija antes de plantar."
        return $false
    }
}

# ─── Comando: help ───────────────────────────────────────────────────────────

function Show-Help {
    Write-Host @"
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
"@
}

# ─── Menu principal ──────────────────────────────────────────────────────────

function Show-MainMenu {
    while ($true) {
        Write-Host ""
        Write-Host "  O que deseja fazer?"
        Write-Host ""
        Write-Host "  1) Plantar projeto novo (neste diretorio)"
        Write-Host "  2) Atualizar o semente (git pull)"
        Write-Host "  3) Configurar defaults pessoais"
        Write-Host "  4) Diagnostico (doctor)"
        Write-Host "  5) Sobre / ajuda"
        Write-Host "  0) Sair"
        Write-Host ""
        $op = Ask "Opcao"
        switch ($op) {
            "1" { Invoke-Plantar; return }
            "2" { Invoke-Update | Out-Null }
            "3" { Invoke-Config }
            "4" { Invoke-Doctor | Out-Null }
            "5" { Show-Help }
            { $_ -in "0", "q", "Q" } { Write-Log "Ate mais!"; return }
            default { Write-Warn "Opcao invalida." }
        }
    }
}

# ─── Dispatch ────────────────────────────────────────────────────────────────

Show-Banner

$command = if ($CmdArgs -and $CmdArgs.Count -gt 0) { $CmdArgs[0].ToLower() } else { "" }

switch ($command) {
    { $_ -in "plantar", "new", "init" } { Invoke-Plantar }
    "update" { if (-not (Invoke-Update)) { exit 1 } }
    "config" { Invoke-Config }
    "doctor" { if (-not (Invoke-Doctor)) { exit 1 } }
    { $_ -in "help", "-h", "--help" } { Show-Help }
    "" { Show-MainMenu }
    default {
        Write-Err "Comando desconhecido: $command"
        Show-Help
        exit 1
    }
}
