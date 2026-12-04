# Token Buddy v2 1-line native plugin installer for Windows PowerShell
# Usage: irm https://raw.githubusercontent.com/Ugochi56/Token-Buddy/main/install.ps1 | iex

$ErrorActionPreference = "Stop"

$RepoRaw = "https://raw.githubusercontent.com/Ugochi56/Token-Buddy/main"

# Auto-detect .gemini root
$Candidates = @()
if ($env:GEMINI_HOME) { $Candidates += $env:GEMINI_HOME }
if ($env:ANTIGRAVITY_HOME) { $Candidates += $env:ANTIGRAVITY_HOME }
$Candidates += (Join-Path $HOME ".gemini")
if ($env:USERPROFILE) { $Candidates += (Join-Path $env:USERPROFILE ".gemini") }

$GeminiRoot = $null
foreach ($c in $Candidates | Select-Object -Unique) {
    if ((Test-Path (Join-Path $c "config")) -or (Test-Path (Join-Path $c "antigravity"))) {
        $GeminiRoot = $c
        break
    }
}
if (-not $GeminiRoot) { $GeminiRoot = Join-Path $HOME ".gemini" }

$ConfigDir = Join-Path $GeminiRoot "config"

# Clean up legacy v1 loose skills & GEMINI.md block to prevent duplicates
foreach ($legacy in @("token-buddy", "token-budget")) {
    $LegacyDir = Join-Path $ConfigDir "skills\$legacy"
    if (Test-Path $LegacyDir) { Remove-Item -Recurse -Force $LegacyDir }
}
$GeminiMd = Join-Path $ConfigDir "GEMINI.md"
if (Test-Path $GeminiMd) {
    $Existing = Get-Content -Raw -Path $GeminiMd
    $Pattern = "(?s)\r?\n?<!-- TOKEN-BUDDY:START -->.*?<!-- TOKEN-BUDDY:END -->\r?\n?"
    if ($Existing -match $Pattern) {
        $Cleaned = ([regex]::Replace($Existing, $Pattern, "`r`n")).Trim()
        if ($Cleaned.Length -gt 0) {
            Set-Content -Path $GeminiMd -Value ($Cleaned + "`r`n") -Encoding UTF8
        } else {
            Remove-Item -Force $GeminiMd
        }
    }
}

# Install native Antigravity plugin bundle
$PluginDest = Join-Path $ConfigDir "plugins\token-buddy"
$SkillDest = Join-Path $PluginDest "skills\token-buddy"
New-Item -ItemType Directory -Force -Path (Join-Path $PluginDest "rules") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $PluginDest "assets") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $SkillDest "scripts") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $SkillDest "references") | Out-Null

$Downloads = @(
    @{ Url = "$RepoRaw/plugin.json"; Out = (Join-Path $PluginDest "plugin.json") },
    @{ Url = "$RepoRaw/README.md"; Out = (Join-Path $PluginDest "README.md") },
    @{ Url = "$RepoRaw/rules/AGENTS.md"; Out = (Join-Path $PluginDest "rules\AGENTS.md") },
    @{ Url = "$RepoRaw/assets/token-buddy-banner.webp"; Out = (Join-Path $PluginDest "assets\token-buddy-banner.webp") },
    @{ Url = "$RepoRaw/.agents/skills/token-buddy/SKILL.md"; Out = (Join-Path $SkillDest "SKILL.md") },
    @{ Url = "$RepoRaw/.agents/skills/token-buddy/references/complexity-rubric.md"; Out = (Join-Path $SkillDest "references\complexity-rubric.md") },
    @{ Url = "$RepoRaw/.agents/skills/token-buddy/scripts/locate_gemini.py"; Out = (Join-Path $SkillDest "scripts\locate_gemini.py") },
    @{ Url = "$RepoRaw/.agents/skills/token-buddy/scripts/dashboard.py"; Out = (Join-Path $SkillDest "scripts\dashboard.py") }
)

Write-Host "Installing Token Buddy v2 plugin into $PluginDest ..." -ForegroundColor Cyan
foreach ($item in $Downloads) {
    Invoke-RestMethod -Uri $item.Url -OutFile $item.Out
}

# Create `token-buddy` CLI launcher
$BinDir = Join-Path $HOME ".local\bin"
New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
$Dashboard = Join-Path $SkillDest "scripts\dashboard.py"
$Shim = Join-Path $BinDir "token-buddy.cmd"
"@echo off`r`npython `"$Dashboard`" %*`r`n" | Set-Content -Path $Shim -Encoding ASCII

Write-Host ""
Write-Host "Token Buddy v2 installed as a native Antigravity plugin!" -ForegroundColor Green
Write-Host "  Plugin   : $PluginDest"
Write-Host "  Manage   : /plugin -> Token Buddy (enable/disable in 1 click)"
Write-Host "  Launcher : $Shim"
if (($env:PATH -split ";") -notcontains $BinDir) {
    Write-Host "  Note     : Add $BinDir to PATH, or run: python `"$Dashboard`"" -ForegroundColor Yellow
} else {
    Write-Host "  Live CLI : token-buddy --watch 5" -ForegroundColor Cyan
}

# Auto-run the dashboard immediately
python "$Dashboard"
