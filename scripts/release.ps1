# Prepares and publishes a release. Only the Owner runs this. See docs/RELEASING.md.
#   .\scripts\release.cmd prepare                     checks, suggests a version, writes a notes draft. Changes nothing.
#   .\scripts\release.cmd publish -Version 1.5.0      checks again, creates the GitHub Release, marks tickets released.
param(
    [Parameter(Mandatory, Position = 0)][ValidateSet('prepare', 'publish')][string]$Step,
    [string]$Version,
    [string]$CiWorkflow = 'ci.yml'
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'The GitHub CLI (gh) is missing. Run scripts\setup-dev-machine.cmd first.' }

function Invoke-Gh {
    $output = & gh @args
    if ($LASTEXITCODE -ne 0) { throw "gh $($args -join ' ') failed (exit $LASTEXITCODE)" }
    return $output
}

# For questions gh may answer with an error message (for example "release not found").
# Windows PowerShell 5.1 would stop the script on that message, so it is allowed here.
# Write lists like --json 'a,b' in quotes: unquoted, PowerShell splits a,b into two words.
function Invoke-GhQuiet {
    $ErrorActionPreference = 'Continue'
    return (& gh @args 2>$null)
}

function Stop-Release($why) {
    Write-Host ''
    Write-Host "Not ready to release: $why"
    exit 1
}

# ---- What's on main, and is it checked? ----
$repo   = Invoke-Gh repo view --json 'nameWithOwner,defaultBranchRef' | ConvertFrom-Json
$branch = $repo.defaultBranchRef.name
$sha    = (Invoke-Gh api "repos/$($repo.nameWithOwner)/commits/$branch" --jq .sha).Trim()
Write-Host "Latest $branch commit: $($sha.Substring(0,7))"

$ci = Invoke-Gh run list --workflow $CiWorkflow --branch $branch --event push --limit 1 --json 'headSha,status,conclusion,url' | ConvertFrom-Json | Select-Object -First 1
if (-not $ci -or $ci.headSha -ne $sha) { Stop-Release "CI hasn't run on this commit yet. Wait for it, then run this again." }
if ($ci.status -ne 'completed')       { Stop-Release "CI is still running on this commit: $($ci.url)" }
if ($ci.conclusion -ne 'success')      { Stop-Release "CI failed on this commit: $($ci.url)" }
Write-Host 'CI: green'

$unchecked = @(Invoke-Gh issue list --state open --label testing --json 'number,title' | ConvertFrom-Json) +
             @(Invoke-Gh issue list --state open --label human-testing --json 'number,title' | ConvertFrom-Json)
if ($unchecked.Count) {
    $list = ($unchecked | ForEach-Object { "#$($_.number) $($_.title)" }) -join '; '
    Stop-Release "these are merged but not checked yet: $list. Wait for them."
}

$tickets = @(Invoke-Gh issue list --state open --label tested --limit 200 --json 'number,title,labels' | ConvertFrom-Json |
    Sort-Object number)
if (-not $tickets.Count) { Stop-Release 'no tickets are `tested`, so there is nothing to release.' }
$numbers = ($tickets | ForEach-Object { $_.number }) -join ','
Write-Host "Tickets in this release: $numbers"

function Get-Kind($ticket) {
    $names = @($ticket.labels | ForEach-Object { $_.name })
    if ($names -contains 'bug') { return 'Fixed' }
    if ($names -contains 'cleanup') { return 'Behind the scenes' }
    return 'New'
}

$repoName = ($repo.nameWithOwner -split '/')[1]
$notesDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'release-notes'

if ($Step -eq 'prepare') {
    # Suggest the next version from the last release.
    $last = (Invoke-GhQuiet release list --limit 1 --json tagName --jq '.[0].tagName')
    $hasNew = @($tickets | Where-Object { (Get-Kind $_) -eq 'New' }).Count -gt 0
    if ($last -match '^v?(\d+)\.(\d+)\.(\d+)$') {
        $major = [int]$Matches[1]; $minor = [int]$Matches[2]; $fix = [int]$Matches[3]
        $suggest = if ($hasNew) { "$major.$($minor + 1).0" } else { "$major.$minor.$($fix + 1)" }
        Write-Host "Last release: $last. Suggested version: $suggest (change it if this is a big change)."
    } else {
        $suggest = '1.0.0'
        Write-Host "No earlier release found. Suggested version: $suggest"
    }

    $lines = @("<!-- tickets: $numbers -->", "<!-- commit: $sha -->", '')
    foreach ($section in @('New', 'Improved', 'Fixed')) {
        $lines += "## $section", ''
        foreach ($t in $tickets | Where-Object { (Get-Kind $_) -eq $section }) { $lines += "- $($t.title) (#$($t.number))" }
        $lines += ''
    }
    $cleanups = @($tickets | Where-Object { (Get-Kind $_) -eq 'Behind the scenes' }).Count
    if ($cleanups) { $lines += '## Behind the scenes', '', "- $cleanups improvements to keep the app reliable and easy to maintain.", '' }

    New-Item -ItemType Directory -Force $notesDir | Out-Null
    $file = Join-Path $notesDir "$repoName-v$suggest.md"
    Set-Content -Path $file -Value $lines -Encoding UTF8
    Write-Host ''
    Write-Host "Draft notes: $file"
    Write-Host 'Next: rewrite the notes for users, smoke-test the critical workflows, then:'
    Write-Host "  .\scripts\release.cmd publish -Version $suggest"
    Write-Host '(If you choose another version, rename the file to match.)'
    exit 0
}

# ---- publish ----
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw 'Give the version as three numbers, for example:  publish -Version 1.5.0' }
$tag  = "v$Version"
$file = Join-Path $notesDir "$repoName-$tag.md"
if (-not (Test-Path $file)) { Stop-Release "no notes found at $file. Run 'prepare' first (and rename the draft if you changed the version)." }
$notes = Get-Content $file -Raw
if ($notes -notmatch "<!-- tickets: $numbers -->") { Stop-Release "the tested tickets changed since the draft (now $numbers). Run 'prepare' again." }
if ($notes -notmatch "<!-- commit: $sha -->")      { Stop-Release "main has a new commit since the draft. Run 'prepare' again." }
if (Invoke-GhQuiet release view $tag)              { Stop-Release "a release called $tag already exists." }

Write-Host ''
Write-Host "About to publish $tag on commit $($sha.Substring(0,7)) with tickets $numbers."
Write-Host 'Have you smoke-tested every critical workflow on this version?'
$typed = Read-Host "Type $tag to publish, or anything else to stop"
if ($typed -ne $tag) { Write-Host 'Stopped. Nothing changed.'; exit 1 }

# The hidden lines stay in the local file only, not in the published notes.
$published = ($notes -replace '(?m)^<!-- (tickets|commit): .* -->\r?\n', '').Trim()
$tmp = [IO.Path]::GetTempFileName()
Set-Content -Path $tmp -Value $published -Encoding UTF8
Invoke-Gh release create $tag --target $sha --title $tag --notes-file $tmp | Out-Null
Remove-Item $tmp
Write-Host "Published $tag."

foreach ($t in $tickets) {
    Invoke-Gh issue edit $t.number --remove-label tested --add-label released | Out-Null
    Invoke-Gh issue close $t.number --comment "Released in $tag." | Out-Null
    Write-Host "  #$($t.number) released and closed"
}
Write-Host ''
Write-Host 'Next: deploy (docs/RELEASING.md step 5), then tell people (step 6).'
