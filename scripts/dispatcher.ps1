# The Dispatcher: reads every open ticket's labels and starts the AI job each one needs.
# It uses no AI. It runs on GitHub (.github/workflows/dispatcher.yml) whenever a person changes a
# label, CI finishes, or an AI job ends. Every run looks at everything afresh, so running it twice
# does no harm.
#
# See what it would do, changing nothing (needs gh signed in):
#   .\scripts\dispatcher.cmd -DryRun
param(
    [switch]$DryRun,
    [int]$CoderLimit = $(if ($env:CODER_LIMIT) { [int]$env:CODER_LIMIT } else { 1 }),
    [string]$RequiredCheck = $(if ($env:REQUIRED_CHECK) { $env:REQUIRED_CHECK } else { 'build-and-test' })
)
$ErrorActionPreference = 'Stop'

# Which label starts which role, and the workflow that runs it.
$RoleTable = [ordered]@{
    Manager  = @{ Label = 'new';          Workflow = 'role-manager.yml' }
    Designer = @{ Label = 'needs-design'; Workflow = 'role-designer.yml' }
    Coder    = @{ Label = 'ready';        Workflow = 'role-coder.yml' }
    Reviewer = @{ Label = 'in-review';    Workflow = 'role-reviewer.yml' }
    Tester   = @{ Label = 'testing';      Workflow = 'role-tester.yml' }
}
# Tickets with any of these wait for a person. Nothing is started for them.
$WaitLabels = @('on-hold', 'blocked', 'needs-owner', 'design-review')

function Get-TicketFromPullRequest($body) {
    # The pull request template has a line "Ticket: #12".
    if ($body -match '(?im)^\s*Ticket:\s*#(\d+)') { return [int]$Matches[1] }
    return $null
}

function Get-PriorityRank($labels) {
    if ($labels -contains 'p1') { return 1 }
    if ($labels -contains 'p2') { return 2 }
    if ($labels -contains 'p3') { return 3 }
    return 4
}

# Decides what to do. Reads only the data it's given, changes nothing, so it can be tested.
#   Issues:          objects with Number, Labels (names), CreatedAt
#   PullRequests:    objects with Number, Body, IsDraft
#   Checks:          hashtable: pull request number -> @{ State = 'pass'|'fail'|'pending'; Link = url }
#   ActiveRunTitles: titles of role jobs queued or running, such as "Coder #12"
#   EnabledRoles:    role names whose workflow exists and is switched on
function Get-DispatchPlan($Issues, $PullRequests, $Checks, $ActiveRunTitles, $EnabledRoles, $CoderLimit) {
    $plan = New-Object System.Collections.ArrayList
    $open = @($Issues | Where-Object {
        $labels = $_.Labels
        -not ($WaitLabels | Where-Object { $labels -contains $_ })
    })

    function Add-Start($role, $issue, $inputs) {
        $title = "$role #$($issue.Number)"
        if ($ActiveRunTitles -contains $title) { return }          # already running
        if ($EnabledRoles -notcontains $role) { return }           # role not switched on yet
        [void]$plan.Add([pscustomobject]@{ Action = 'start'; Role = $role; Issue = $issue.Number; Inputs = $inputs })
    }

    # Manager, Designer, Tester: one job per ticket with the starting label.
    foreach ($role in @('Manager', 'Designer', 'Tester')) {
        foreach ($issue in $open | Where-Object { $_.Labels -contains $RoleTable[$role].Label }) {
            Add-Start $role $issue @{ issue = "$($issue.Number)" }
        }
    }

    # Reviewer: tickets in review, once CI has finished on their pull request.
    foreach ($issue in $open | Where-Object { $_.Labels -contains 'in-review' }) {
        $pr = $PullRequests | Where-Object { -not $_.IsDraft -and (Get-TicketFromPullRequest $_.Body) -eq $issue.Number } | Select-Object -First 1
        if (-not $pr) {
            [void]$plan.Add([pscustomobject]@{ Action = 'label'; Issue = $issue.Number; Add = @('needs-owner'); Remove = @()
                Comment = "This ticket is in review, but no open pull request says ``Ticket: #$($issue.Number)``. Please check, then remove ``needs-owner``." })
            continue
        }
        $check = $Checks[$pr.Number]
        if (-not $check -or $check.State -eq 'pending') { continue }  # CI hasn't finished; it calls us when it does
        if ($check.State -eq 'pass') {
            Add-Start 'Reviewer' $issue @{ issue = "$($issue.Number)"; pr = "$($pr.Number)" }
        } else {
            [void]$plan.Add([pscustomobject]@{ Action = 'label'; Issue = $issue.Number; Add = @('changes-requested'); Remove = @('in-review')
                Comment = "CI failed on pull request #$($pr.Number), so it's back with a Coder. The failing check: $($check.Link)" })
        }
    }

    # Coders: returned work first, then priority, then oldest, up to the limit.
    # Returned work is `changes-requested`, from the Reviewer, CI, a person, or the Tester after
    # merging. The Tester's has no open pull request; the Coder makes a new branch for it.
    if ($EnabledRoles -contains 'Coder') {
        $busy = @($open | Where-Object { $_.Labels -contains 'coding' }).Count
        $line = @($open | Where-Object { $_.Labels -contains 'changes-requested' -or $_.Labels -contains 'ready' } |
            Sort-Object @{ Expression = { if ($_.Labels -contains 'changes-requested') { 0 } else { 1 } } },
                        @{ Expression = { Get-PriorityRank $_.Labels } },
                        @{ Expression = { $_.CreatedAt } })
        foreach ($issue in $line) {
            if ($busy -ge $CoderLimit) { break }
            if ($ActiveRunTitles -contains "Coder #$($issue.Number)") { continue }
            $from = if ($issue.Labels -contains 'changes-requested') { 'changes-requested' } else { 'ready' }
            # Mark it taken before starting, so a second Dispatcher run can't start it again.
            [void]$plan.Add([pscustomobject]@{ Action = 'label'; Issue = $issue.Number; Add = @('coding'); Remove = @($from); Comment = $null })
            [void]$plan.Add([pscustomobject]@{ Action = 'start'; Role = 'Coder'; Issue = $issue.Number; Inputs = @{ issue = "$($issue.Number)" } })
            $busy++
        }
    }
    return $plan
}

# ---- Reading from GitHub and acting (not used by the tests) ----

function Invoke-Gh {
    $output = & gh @args
    if ($LASTEXITCODE -ne 0) { throw "gh $($args -join ' ') failed (exit $LASTEXITCODE)" }
    return $output
}

# For questions gh may answer with an error message (for example "no checks yet").
# Windows PowerShell 5.1 would stop the script on that message, so it is allowed here.
# Write lists like --json 'a,b' in quotes: unquoted, PowerShell splits a,b into two words.
function Invoke-GhQuiet {
    $ErrorActionPreference = 'Continue'
    return (& gh @args 2>$null)
}

function Read-GitHubState {
    $issues = Invoke-Gh issue list --state open --limit 300 --json 'number,labels,createdAt' | ConvertFrom-Json |
        ForEach-Object { [pscustomobject]@{ Number = $_.number; Labels = @($_.labels | ForEach-Object { $_.name }); CreatedAt = [datetime]$_.createdAt } }

    $prs = Invoke-Gh pr list --state open --limit 100 --json 'number,body,isDraft' | ConvertFrom-Json |
        ForEach-Object { [pscustomobject]@{ Number = $_.number; Body = $_.body; IsDraft = $_.isDraft } }

    $checks = @{}
    foreach ($pr in $prs) {
        # gh pr checks exits non-zero while checks fail or are pending; the JSON is still printed.
        $raw = Invoke-GhQuiet pr checks $pr.Number --json 'name,bucket,link'
        if (-not $raw) { continue }
        $check = $raw | ConvertFrom-Json | Where-Object { $_.name -eq $RequiredCheck } | Select-Object -First 1
        if (-not $check) { continue }
        $state = switch ($check.bucket) { 'pass' { 'pass' } 'fail' { 'fail' } 'cancel' { 'fail' } default { 'pending' } }
        $checks[$pr.Number] = @{ State = $state; Link = $check.link }
    }

    $workflows = Invoke-Gh workflow list --all --json 'path,state' | ConvertFrom-Json
    $enabled = @(); $activeTitles = @()
    foreach ($role in $RoleTable.Keys) {
        $file = $RoleTable[$role].Workflow
        $wf = $workflows | Where-Object { $_.path -like "*/$file" } | Select-Object -First 1
        if (-not $wf -or $wf.state -ne 'active') { continue }
        $enabled += $role
        $runs = Invoke-Gh run list --workflow $file --limit 50 --json 'status,displayTitle' | ConvertFrom-Json
        $activeTitles += @($runs | Where-Object { $_.status -in @('queued', 'in_progress', 'waiting', 'pending', 'requested') } | ForEach-Object { $_.displayTitle })
    }
    return @{ Issues = $issues; PullRequests = $prs; Checks = $checks; ActiveRunTitles = $activeTitles; EnabledRoles = $enabled }
}

function Invoke-Plan($plan) {
    foreach ($step in $plan) {
        if ($step.Action -eq 'label') {
            Write-Host "Ticket #$($step.Issue): add [$($step.Add -join ', ')], remove [$($step.Remove -join ', ')]"
            if ($DryRun) { continue }
            $labelArgs = @()
            foreach ($l in $step.Add) { $labelArgs += @('--add-label', $l) }
            foreach ($l in $step.Remove) { $labelArgs += @('--remove-label', $l) }
            Invoke-Gh issue edit $step.Issue @labelArgs | Out-Null
            if ($step.Comment) { Invoke-Gh issue comment $step.Issue --body $step.Comment | Out-Null }
        } else {
            $file = $RoleTable[$step.Role].Workflow
            $fields = @(); foreach ($k in $step.Inputs.Keys) { $fields += @('-f', "$k=$($step.Inputs[$k])") }
            Write-Host "Ticket #$($step.Issue): start the $($step.Role) ($file $($fields -join ' '))"
            if ($DryRun) { continue }
            Invoke-Gh workflow run $file @fields | Out-Null
        }
    }
    if (-not $plan.Count) { Write-Host 'Nothing to start.' }
}

# Run only when called as a script, not when the tests load the functions.
if ($MyInvocation.InvocationName -ne '.') {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'The GitHub CLI (gh) is missing.' }
    if ($DryRun) { Write-Host '(Dry run: nothing will change.)' }
    $state = Read-GitHubState
    Write-Host "Roles switched on: $($state.EnabledRoles -join ', '). Coder limit: $CoderLimit."
    $plan = Get-DispatchPlan $state.Issues $state.PullRequests $state.Checks $state.ActiveRunTitles $state.EnabledRoles $CoderLimit
    Invoke-Plan $plan
}
