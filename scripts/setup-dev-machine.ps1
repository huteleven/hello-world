# Sets up a Windows machine for development: installs the tools, checks each one,
# sets your Git name and email, and signs the GitHub command line in.
# Safe to run again: anything already installed is skipped.
#
# Run from the repository folder:   .\scripts\setup-dev-machine.cmd
# Only check, change nothing:       .\scripts\setup-dev-machine.cmd -CheckOnly
param(
    [switch]$CheckOnly,
    [string]$Name,
    [string]$Email
)
$ErrorActionPreference = 'Stop'

# The .NET version the projects use. Change it here when the team moves on.
$DotNetMajor = 11
# The Python version to install. Change it here when the team moves on.
$PythonVersion = '3.15'

$tools = @(
    @{ Label = 'Git';                Command = 'git';  WingetId = 'Git.Git' },
    @{ Label = ".NET SDK $DotNetMajor"; Command = 'dotnet'; WingetId = "Microsoft.DotNet.SDK.$DotNetMajor" },
    @{ Label = 'Visual Studio Code'; Command = 'code'; WingetId = 'Microsoft.VisualStudioCode' },
    @{ Label = 'GitHub CLI';         Command = 'gh';   WingetId = 'GitHub.cli' },
    # Node.js: npm runs the Tester's browser (Playwright) and the duplicate-code report.
    @{ Label = 'Node.js';            Command = 'node'; WingetId = 'OpenJS.NodeJS.LTS' },
    # Python: for scripts agents write. PrependPath puts it ahead of Windows'
    # "python" shortcut, which only opens the Microsoft Store.
    @{ Label = 'Python';             Command = 'python'; WingetId = "Python.Python.$PythonVersion"
       Override = '/quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1 Include_test=0' },
    @{ Label = 'Claude Code';        Command = 'claude'; WingetId = $null }
)

function Update-SessionPath {
    # Picks up programs installed a moment ago, without opening a new window.
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
    $claudeBin = Join-Path $HOME '.local\bin'
    $env:Path = "$machine;$user;$claudeBin"
}

function Test-ToolReady($tool) {
    if (-not (Get-Command $tool.Command -ErrorAction SilentlyContinue)) { return $false }
    if ($tool.Command -eq 'dotnet') {
        # dotnet may be present with only older versions.
        $sdks = & dotnet --list-sdks 2>$null
        return [bool]($sdks | Where-Object { $_ -match "^$DotNetMajor\." })
    }
    if ($tool.Command -eq 'python') {
        # Windows has a "python" shortcut that only opens the Microsoft Store.
        # Real Python answers with its version.
        $version = try { & python --version 2>$null } catch { '' }
        return "$version" -match '^Python 3\.'
    }
    return $true
}

function Get-ToolVersion($tool) {
    try {
        $out = & $tool.Command --version 2>$null | Select-Object -First 1
        return "$out".Trim()
    } catch { return '' }
}

function Install-Tool($tool) {
    Write-Host "  Installing $($tool.Label)..."
    if ($tool.WingetId -and $tool.Override) {
        winget install --id $tool.WingetId -e --override $tool.Override --accept-package-agreements --accept-source-agreements
    } elseif ($tool.WingetId) {
        winget install --id $tool.WingetId -e --silent --accept-package-agreements --accept-source-agreements
    } else {
        # Claude Code: Anthropic's official Windows installer.
        Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
    }
    Update-SessionPath
}

Write-Host ''
Write-Host '== Checking this machine'
if ($env:OS -ne 'Windows_NT') { throw 'This script is for Windows.' }
if (-not $CheckOnly -and -not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'winget (the Windows app installer) is missing. Install "App Installer" from the Microsoft Store, then run this again.'
}
Update-SessionPath

$results = @()
foreach ($tool in $tools) {
    if (Test-ToolReady $tool) {
        $results += [pscustomobject]@{ Tool = $tool.Label; Status = 'OK'; Version = (Get-ToolVersion $tool) }
        continue
    }
    if ($CheckOnly) {
        $results += [pscustomobject]@{ Tool = $tool.Label; Status = 'MISSING'; Version = '' }
        continue
    }
    try { Install-Tool $tool } catch { Write-Host "  $($tool.Label) did not install: $($_.Exception.Message)" }
    if (Test-ToolReady $tool) {
        $results += [pscustomobject]@{ Tool = $tool.Label; Status = 'INSTALLED'; Version = (Get-ToolVersion $tool) }
    } else {
        $results += [pscustomobject]@{ Tool = $tool.Label; Status = 'FAILED'; Version = 'Close this window, open a new one, and run again' }
    }
}

Write-Host ''
Write-Host '== Git name and email'
$gitReady = (Get-Command git -ErrorAction SilentlyContinue) -ne $null
$currentName  = if ($gitReady) { (& git config --global user.name) 2>$null }
$currentEmail = if ($gitReady) { (& git config --global user.email) 2>$null }
if (-not $gitReady) {
    $gitStatus = 'Waiting for Git'
} elseif ($currentName -and $currentEmail) {
    $gitStatus = 'OK'
    Write-Host "  Already set: $currentName"
} elseif ($CheckOnly) {
    $gitStatus = 'NOT SET'
} else {
    if (-not $Name)  { $Name  = Read-Host '  Your full name (shown on your commits)' }
    if (-not $Email) { $Email = Read-Host '  The email address on your GitHub account' }
    & git config --global user.name  $Name
    & git config --global user.email $Email
    $gitStatus = 'SET'
}
$results += [pscustomobject]@{ Tool = 'Git name and email'; Status = $gitStatus; Version = '' }

Write-Host ''
Write-Host '== GitHub sign-in'
# gh reports "not logged in" as an error message. Windows PowerShell 5.1 would
# stop the whole script on it, so these calls run with errors allowed.
function Test-GitHubSignedIn {
    $ErrorActionPreference = 'Continue'
    & gh auth status *> $null
    return ($LASTEXITCODE -eq 0)
}
function Invoke-GitHubSignIn {
    $ErrorActionPreference = 'Continue'
    & gh auth login --hostname github.com --git-protocol https --web
}

$ghStatus = 'Waiting for GitHub CLI'
if (Get-Command gh -ErrorAction SilentlyContinue) {
    if (Test-GitHubSignedIn) {
        $ghStatus = 'OK'
    } elseif ($CheckOnly) {
        $ghStatus = 'NOT SIGNED IN'
    } else {
        Write-Host '  A browser page opens. Copy the code shown here into it.'
        Invoke-GitHubSignIn
        $ghStatus = if (Test-GitHubSignedIn) { 'SIGNED IN' } else { 'NOT SIGNED IN' }
    }
}
$results += [pscustomobject]@{ Tool = 'GitHub sign-in'; Status = $ghStatus; Version = '' }

Write-Host ''
Write-Host '== Result'
$results | Format-Table -AutoSize | Out-String | Write-Host

$problems = $results | Where-Object { $_.Status -notin @('OK', 'INSTALLED', 'SET', 'SIGNED IN') }
if ($problems) {
    if ($CheckOnly) {
        Write-Host 'Some items are missing. Run without -CheckOnly to set them up.'
    } else {
        Write-Host 'Some items need attention (see above). Fix them, then run this again.'
    }
    exit 1
}
Write-Host 'All set. One step left: type  claude  and sign in with your Claude account, then /exit.'
exit 0
