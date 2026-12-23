<#
.SYNOPSIS
    Deploys the FullTeaching SUT with Docker Compose. All GIISE2EBench demonstrators share this interface.

.DESCRIPTION
    Documentation: https://github.com/augustocristian/giise2ebench#deployment-of-the-suts

    up       fetch the SUT if needed, build, start and wait until it answers (default)
    down     stop the SUT and delete its data
    logs     print the logs of the SUT
    build    build the images of the SUT
    images   list the images built by "build"
    fetch    download the SUT again (only for SUTs that are not committed)

.EXAMPLE
    .\deploy.ps1
.EXAMPLE
    .\deploy.ps1 down
#>
param(
    [Parameter(Position = 0)]
    [ValidateSet("up", "down", "logs", "build", "images", "fetch")]
    [string]$Command = "up",
    [switch]$NoBuild
)

Set-Location $PSScriptRoot

# -- SUT configuration (the only block that differs between demonstrators) ----
$Project = "fullteaching"
$Url = "https://localhost:5000"
$ComposeArgs = @("-f", "sut/docker-compose.yml", "-f", "docker-compose.sut-openvidu.yml")
$Services = @()
$Images = @("fullteaching-full-teaching")
function Test-Ready {
    $log = docker compose -p $Project @ComposeArgs logs full-teaching | Out-String
    return ($log -match "Started Application") -and (Test-Url $Url)
}
$RepoUrl = "https://github.com/giis-uniovi/retorch-st-fullteaching.git"
$Ref = if ($env:FULLTEACHING_REF) { $env:FULLTEACHING_REF } else { "86bb66e9bf93e5e3cd440933aac18017d4e6b6b1" }   # pinned commit; override it with $env:FULLTEACHING_REF
function Test-SutPresent { (Test-Path "sut/docker-compose.yml") -and (Test-Path "testselenium-java") }
function Get-Sut([switch]$Force) {
    if (-not $Force -and (Test-SutPresent)) { return }
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
    $clone = Join-Path $tmp "repo"
    Write-Host "==> Fetching $RepoUrl at $Ref"
    git init -q $clone
    if ($LASTEXITCODE -eq 0) { git -C $clone config core.longpaths true }
    if ($LASTEXITCODE -eq 0) { git -C $clone fetch -q --depth 1 $RepoUrl $Ref }
    if ($LASTEXITCODE -eq 0) { git -C $clone checkout -q FETCH_HEAD }
    if ($LASTEXITCODE -ne 0) { Write-Error "Could not fetch the SUT."; exit 1 }
    Remove-Item -Recurse -Force (Join-Path $clone ".git")
    foreach ($dir in "sut", "testselenium-java") { if (Test-Path $dir) { Remove-Item -Recurse -Force $dir } }
    Move-Item -Path (Join-Path $clone "sut") -Destination "sut"
    Move-Item -Path $clone -Destination "testselenium-java"
    # Upstream builds the SUT from ./sut relative to the suite, but here sut/ lives at the repository root.
    $file = Join-Path $PSScriptRoot "testselenium-java/docker-compose.yml"
    $content = [System.IO.File]::ReadAllText($file) -replace '(?m)^([ \t]*context:[ \t]*)\./sut[ \t]*(\r?)$', '${1}../sut${2}'
    [System.IO.File]::WriteAllText($file, $content, (New-Object System.Text.UTF8Encoding($false)))
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
function Complete-Up { }

# -- Common to every demonstrator ---------------------------------------------
function Invoke-Compose {
    docker compose -p $Project @ComposeArgs @args
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

# curl.exe accepts the self-signed certificates of the SUTs on every PowerShell version.
function Test-Url([string]$Address) {
    curl.exe -ksf -o NUL --max-time 5 $Address
    return $LASTEXITCODE -eq 0
}

switch ($Command) {
    "images" { $Images }
    "fetch"  { Get-Sut -Force }
    "build"  { Get-Sut; Invoke-Compose build }
    "logs"   { if (Test-SutPresent) { Invoke-Compose logs --no-color } }
    "down"   { if (Test-SutPresent) { Invoke-Compose down -v --remove-orphans } }
    "up" {
        Get-Sut
        $buildFlag = if ($NoBuild) { "--no-build" } else { "--build" }
        Invoke-Compose up -d $buildFlag @Services
        Write-Host "==> Waiting for the SUT ($Url)"
        $watch = [System.Diagnostics.Stopwatch]::StartNew()
        while (-not (Test-Ready)) {
            if ($watch.Elapsed.TotalSeconds -ge 300) {
                Invoke-Compose ps -a
                Invoke-Compose logs --no-color --tail 100
                Write-Error "The SUT did not become ready within 5 minutes."
                exit 1
            }
            Start-Sleep -Seconds 5
        }
        Complete-Up
        Write-Host "==> SUT ready after $([int]$watch.Elapsed.TotalSeconds)s: $Url"
    }
}
