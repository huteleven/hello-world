# Creates (or updates) the ticket labels the process runs on.
# Run from the repository folder:  .\scripts\create-labels.cmd
# Or for another repository:       .\scripts\create-labels.cmd -Repo <org>/<repository>
# Safe to run again: existing labels are updated, nothing is deleted.
param([string]$Repo)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'The GitHub CLI (gh) is missing. Run scripts\setup-dev-machine.cmd first.' }

$labels = @(
    @('new',               'ededed', 'Request, not yet written up'),
    @('needs-design',      'c5def5', 'Changes a screen; goes to the Designer'),
    @('design-check',      'f9d0c4', 'Optional: a person reviews the screen design before coding'),
    @('design-review',     'fef2c0', 'The design reviewer is looking at the design'),
    @('needs-owner',       'd93f0b', 'Waits for the Owner: a question or approval'),
    @('ready',             '0e8a16', 'Approved; waits in line for a Coder'),
    @('coding',            '1d76db', 'A Coder has it'),
    @('in-review',         '5319e7', 'Pull request open; Reviewer checks it'),
    @('changes-requested', 'e99695', 'Sent back to a Coder'),
    @('human-check',       '5319e7', 'Optional: a person clicks through it before merge'),
    @('human-testing',     'd4c5f9', 'A person is clicking through the pull request'),
    @('approved',          '0e8a16', 'Reviewed; waits for the Owner to merge'),
    @('testing',           'fbca04', 'Merged; the Tester tries it'),
    @('tested',            'c2e0c6', 'Tester found it fine; waits for a release'),
    @('released',          'cccccc', 'In a release; closed'),
    @('on-hold',           'fbca04', 'Parked by the Owner; the Dispatcher skips it'),
    @('blocked',           'b60205', 'Waits on someone other than the Owner; see comment'),
    @('bug',               'd73a4a', 'Kind: something is wrong'),
    @('cleanup',           'bfdadc', 'Kind: works, but duplicated or messy'),
    @('p1',                'b60205', 'Priority: first'),
    @('p2',                'd93f0b', 'Priority: normal'),
    @('p3',                'fef2c0', 'Priority: when there is time')
)

$repoArgs = if ($Repo) { @('--repo', $Repo) } else { @() }
$failed = 0
foreach ($l in $labels) {
    & gh label create $l[0] --color $l[1] --description $l[2] --force @repoArgs
    if ($LASTEXITCODE -ne 0) { $failed++ }
}
if ($failed) { Write-Host "$failed label(s) failed. Check you're signed in (gh auth status) and have admin access."; exit 1 }
Write-Host "All $($labels.Count) labels are in place."
