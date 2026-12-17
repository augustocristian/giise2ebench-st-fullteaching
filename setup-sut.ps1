<#
.SYNOPSIS
    Fetch the SUT and the Selenium test suite for this benchmark.

.DESCRIPTION
    Clones https://github.com/giis-uniovi/retorch-st-fullteaching and splits it into:
      ./sut            - the FullTeaching application (System Under Test)
      ./testselenium-java   - everything else (Selenium/Java E2E test suite, RETORCH
                           config, pom.xml, docker-compose files, etc.)

    Both folders are gitignored: they are fetched on demand, never committed.
    The upstream commit is pinned, so every run fetches the same version of both folders.
    Set $env:FULLTEACHING_REF to a commit or branch to fetch another one (e.g. main).

.EXAMPLE
    .\setup-sut.ps1
#>

$ErrorActionPreference = "Stop"

$RepoUrl = "https://github.com/giis-uniovi/retorch-st-fullteaching.git"
$Ref = $(if ($env:FULLTEACHING_REF) { $env:FULLTEACHING_REF } else { "86bb66e9bf93e5e3cd440933aac18017d4e6b6b1" })
$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SutDir = Join-Path $RootDir "sut"
$TestDir = Join-Path $RootDir "testselenium-java"

$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $TmpDir -Force | Out-Null
$CloneDir = Join-Path $TmpDir "repo"

try {
    Write-Host "==> Fetching $RepoUrl at $Ref"
    # core.longpaths avoids "Filename too long" checkout failures on Windows
    # Windows PowerShell 5.1 turns anything git writes to stderr (its progress output) into a
    # terminating error under $ErrorActionPreference = "Stop"; check the exit code instead.
    $PrevPreference = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    git init -q $CloneDir
    if ($LASTEXITCODE -eq 0) { git -C $CloneDir config core.longpaths true }
    if ($LASTEXITCODE -eq 0) { git -C $CloneDir fetch -q --depth 1 $RepoUrl $Ref }
    if ($LASTEXITCODE -eq 0) { git -C $CloneDir checkout -q FETCH_HEAD }
    $CloneExit = $LASTEXITCODE
    $ErrorActionPreference = $PrevPreference
    if ($CloneExit -ne 0) { throw "git clone failed" }

    $ClonedSut = Join-Path $CloneDir "sut"
    if (-not (Test-Path $ClonedSut)) {
        throw "Expected 'sut' folder not found in cloned repo."
    }

    Write-Host "==> Refreshing $SutDir"
    if (Test-Path $SutDir) { Remove-Item -Recurse -Force $SutDir }
    Move-Item -Path $ClonedSut -Destination $SutDir

    Write-Host "==> Refreshing $TestDir"
    if (Test-Path $TestDir) { Remove-Item -Recurse -Force $TestDir }
    Remove-Item -Recurse -Force (Join-Path $CloneDir ".git")
    New-Item -ItemType Directory -Path $TestDir -Force | Out-Null
    Get-ChildItem -Force -Path $CloneDir | ForEach-Object {
        Move-Item -Path $_.FullName -Destination $TestDir
    }

    # Upstream builds the SUT from ./sut relative to testselenium-java/, but here sut/ lives at the repo
    # root (testselenium-java\sut must not exist). Point the compose build context at ../sut instead.
    $ComposeFile = Join-Path $TestDir "docker-compose.yml"
    if (Test-Path $ComposeFile) {
        $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        $Content = [System.IO.File]::ReadAllText($ComposeFile)
        $Patched = $Content -replace '(?m)^([ \t]*context:[ \t]*)\./sut[ \t]*(\r?)$', '${1}../sut${2}'
        if ($Patched -notmatch '(?m)^[ \t]*context:[ \t]*\.\./sut[ \t]*\r?$') {
            throw "Could not point the build context of $ComposeFile at ../sut (upstream layout changed?)."
        }
        [System.IO.File]::WriteAllText($ComposeFile, $Patched, $Utf8NoBom)
    }

    Write-Host "==> Done"
    Write-Host "    sut/           -> $SutDir"
    Write-Host "    testselenium-java/ -> $TestDir"
}
finally {
    Remove-Item -Recurse -Force $TmpDir -ErrorAction SilentlyContinue
}
