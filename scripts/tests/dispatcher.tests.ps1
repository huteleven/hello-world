# Tests for the Dispatcher's decisions, with made-up tickets. Needs no GitHub.
# Run:  powershell -NoProfile -ExecutionPolicy Bypass -File scripts\tests\dispatcher.tests.ps1
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\dispatcher.ps1')

$script:failures = 0
function Assert-That($name, $condition) {
    if ($condition) { Write-Host "  pass  $name" } else { Write-Host "  FAIL  $name"; $script:failures++ }
}
function New-Ticket($number, [string[]]$labels, $daysOld = 1) {
    [pscustomobject]@{ Number = $number; Labels = $labels; CreatedAt = (Get-Date).AddDays(-$daysOld) }
}
function New-PullRequest($number, $ticket, [switch]$Draft) {
    [pscustomobject]@{ Number = $number; Body = "Ticket: #$ticket`n## What changed"; IsDraft = [bool]$Draft }
}
$allRoles = @('Manager', 'Designer', 'Coder', 'Reviewer', 'Tester')
function Get-Plan($issues, $prs = @(), $checks = @{}, $active = @(), $roles = $allRoles, $limit = 1) {
    @(Get-DispatchPlan $issues $prs $checks $active $roles $limit)
}
function Get-Starts($plan, $role) { @($plan | Where-Object { $_.Action -eq 'start' -and $_.Role -eq $role } | ForEach-Object { $_.Issue }) }

Write-Host 'Starting the right role'
$plan = Get-Plan @((New-Ticket 1 'new'), (New-Ticket 2 'needs-design'), (New-Ticket 3 'testing'))
Assert-That 'new starts the Manager'         ((Get-Starts $plan 'Manager') -contains 1)
Assert-That 'needs-design starts the Designer' ((Get-Starts $plan 'Designer') -contains 2)
Assert-That 'testing starts the Tester'      ((Get-Starts $plan 'Tester') -contains 3)

Write-Host 'Waiting for a person'
$plan = Get-Plan @((New-Ticket 1 @('new', 'on-hold')), (New-Ticket 2 @('ready', 'blocked')), (New-Ticket 3 @('new', 'needs-owner')))
Assert-That 'on-hold, blocked and needs-owner start nothing' ($plan.Count -eq 0)

$plan = Get-Plan @((New-Ticket 4 @('ready', 'design-review')))
Assert-That 'no Coder while the design is in review, even if ready' ($plan.Count -eq 0)

Write-Host 'Not starting twice'
$plan = Get-Plan @(New-Ticket 1 'new') -active @('Manager #1')
Assert-That 'a running Manager is not started again' ((Get-Starts $plan 'Manager').Count -eq 0)

Write-Host 'Roles not switched on'
$plan = Get-Plan @((New-Ticket 1 'new'), (New-Ticket 2 'ready')) -roles @('Coder')
Assert-That 'Manager not started when its workflow is off' ((Get-Starts $plan 'Manager').Count -eq 0)
Assert-That 'Coder still starts'                         ((Get-Starts $plan 'Coder') -contains 2)

Write-Host 'The Coder line'
$line = @((New-Ticket 10 @('ready', 'p3') 9), (New-Ticket 11 @('ready', 'p1') 1), (New-Ticket 12 @('ready', 'p1') 5), (New-Ticket 13 @('changes-requested') 1))
$plan = Get-Plan $line -limit 1
Assert-That 'returned work goes first'       ((Get-Starts $plan 'Coder') -join ',' -eq '13')
$plan = Get-Plan $line -limit 3
Assert-That 'then priority, then oldest'     ((Get-Starts $plan 'Coder') -join ',' -eq '13,12,11')
$taken = $plan | Where-Object { $_.Action -eq 'label' -and $_.Issue -eq 12 }
Assert-That 'a started ticket becomes coding' ($taken.Add -contains 'coding' -and $taken.Remove -contains 'ready')
$plan = Get-Plan @((New-Ticket 20 'coding'), (New-Ticket 21 'ready')) -limit 1
Assert-That 'the limit counts tickets already coding' ((Get-Starts $plan 'Coder').Count -eq 0)
$plan = Get-Plan @((New-Ticket 20 @('coding', 'needs-owner')), (New-Ticket 21 'ready')) -limit 1
Assert-That 'a stuck Coder waiting on a person frees its place' ((Get-Starts $plan 'Coder') -contains 21)

Write-Host 'Review and CI'
$prs = @((New-PullRequest 50 30), (New-PullRequest 51 31), (New-PullRequest 52 32), (New-PullRequest 53 33 -Draft))
$checks = @{ 50 = @{ State = 'pass'; Link = 'u' }; 51 = @{ State = 'fail'; Link = 'https://ci/51' }; 52 = @{ State = 'pending'; Link = 'u' } }
$issues = @((New-Ticket 30 'in-review'), (New-Ticket 31 'in-review'), (New-Ticket 32 'in-review'), (New-Ticket 33 'in-review'))
$plan = Get-Plan $issues $prs $checks
$review = $plan | Where-Object { $_.Action -eq 'start' -and $_.Role -eq 'Reviewer' }
Assert-That 'CI passed: Reviewer starts, with the pull request' (@($review).Count -eq 1 -and $review.Issue -eq 30 -and $review.Inputs.pr -eq '50')
$back = $plan | Where-Object { $_.Action -eq 'label' -and $_.Issue -eq 31 }
Assert-That 'CI failed: back to changes-requested' ($back.Add -contains 'changes-requested' -and $back.Remove -contains 'in-review' -and $back.Comment -like '*https://ci/51*')
Assert-That 'CI still running: nothing yet' (-not ($plan | Where-Object { $_.Issue -eq 32 }))
$missing = $plan | Where-Object { $_.Action -eq 'label' -and $_.Issue -eq 33 }
Assert-That 'only a draft pull request: asks the Owner' ($missing.Add -contains 'needs-owner')

Write-Host 'Sent back by the Tester after merging'
# Its pull request is merged, so no open pull request names the ticket.
$plan = Get-Plan @((New-Ticket 40 'changes-requested'), (New-Ticket 41 @('ready', 'p1') 9)) -limit 1
Assert-That 'starts a Coder with no open pull request, ahead of ready work' ((Get-Starts $plan 'Coder') -join ',' -eq '40')
$taken = $plan | Where-Object { $_.Action -eq 'label' -and $_.Issue -eq 40 }
Assert-That 'it becomes coding, changes-requested removed' ($taken.Add -contains 'coding' -and $taken.Remove -contains 'changes-requested')
Assert-That 'no question to the Owner about a missing pull request' (-not ($plan | Where-Object { $_.Issue -eq 40 -and $_.Add -contains 'needs-owner' }))
Assert-That 'no Tester or Reviewer started for it' (-not ($plan | Where-Object { $_.Issue -eq 40 -and $_.Role -in @('Tester', 'Reviewer') }))

Write-Host 'Nothing to do'
$plan = Get-Plan @((New-Ticket 1 'approved'), (New-Ticket 2 'tested'), (New-Ticket 3 'human-testing'))
Assert-That 'approved, tested and human-testing start nothing' ($plan.Count -eq 0)

Write-Host ''
if ($script:failures) { Write-Host "$script:failures test(s) failed."; exit 1 }
Write-Host 'All tests passed.'
