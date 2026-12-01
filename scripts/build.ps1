<#
.SYNOPSIS
    Builds OpenRCT2 with the Mod Manager patches (Windows x64) and packages the release zip.

.DESCRIPTION
    1. Clones OpenRCT2 at the tag the patches were made for (shallow clone, LF line endings).
    2. Applies every file in patches\ in name order.
    3. Downloads the prebuilt dependencies OpenRCT2 uses on Windows (URL and SHA-256 are read from
       openrct2.deps.targets) and checks the hash.
    4. Builds openrct2.sln (Release|x64) with the MSBuild of a Visual Studio that has the C++ tools.
    5. Packages openrct2.exe, openrct2.com (the same exe with the console subsystem, like in the official
       zip) and data\language into dist\.

    The solution is built directly instead of openrct2.proj: openrct2.proj runs inline C# tasks that fail on
    some Visual Studio installs, and only the executables and the language files are needed here because
    the rest of the game data comes from the official OpenRCT2 release.

.PARAMETER Clean
    Deletes the previous OpenRCT2 checkout in build\ and starts again from a fresh clone.

.EXAMPLE
    .\scripts\build.ps1
#>
param(
    [string]$OpenRCT2Tag = 'v0.5.7',
    [string]$WorkDir,
    [string]$OutDir,
    [switch]$Clean
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not $WorkDir) { $WorkDir = Join-Path $repoRoot 'build' }
if (-not $OutDir) { $OutDir = Join-Path $repoRoot 'dist' }
$src = Join-Path $WorkDir "OpenRCT2-$OpenRCT2Tag"

function Invoke-Native([string]$What, [scriptblock]$Command) {
    & $Command
    if ($LASTEXITCODE -ne 0) { throw "$What failed (exit code $LASTEXITCODE)" }
}

# 1-2. OpenRCT2 source with the patches applied
if ($Clean -and (Test-Path $src)) { Remove-Item $src -Recurse -Force }
if (-not (Test-Path $src)) {
    New-Item -ItemType Directory -Force $WorkDir | Out-Null
    Write-Host "Cloning OpenRCT2 $OpenRCT2Tag..."
    Invoke-Native 'git clone' {
        git clone --quiet --depth 1 --branch $OpenRCT2Tag --config core.autocrlf=false --config core.eol=lf `
            https://github.com/OpenRCT2/OpenRCT2.git $src
    }
    foreach ($patch in Get-ChildItem (Join-Path $repoRoot 'patches') -Filter *.patch | Sort-Object Name) {
        Write-Host "Applying $($patch.Name)"
        Invoke-Native "git apply $($patch.Name)" { git -C $src apply --whitespace=nowarn $patch.FullName }
    }
}

# 3. Prebuilt dependencies (SDL2, libpng, zlib, ...)
$libDir = Join-Path $src 'lib\x64'
if (-not (Test-Path (Join-Path $libDir 'include'))) {
    $deps = Get-Content (Join-Path $src 'openrct2.deps.targets') -Raw
    $pattern = '<LibsUrl Condition="''\$\(Platform\)''==''x64''">([^<]+)</LibsUrl>\s*' +
               '<LibsSha256 Condition="''\$\(Platform\)''==''x64''">([0-9a-fA-F]{64})</LibsSha256>'
    $match = [regex]::Match($deps, $pattern)
    if (-not $match.Success) { throw 'Could not find the x64 LibsUrl and LibsSha256 in openrct2.deps.targets' }
    $url = $match.Groups[1].Value
    $sha256 = $match.Groups[2].Value
    $zip = Join-Path $WorkDir (Split-Path $url -Leaf)
    if (-not (Test-Path $zip)) {
        Write-Host "Downloading $url"
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip
    }
    $actual = (Get-FileHash $zip -Algorithm SHA256).Hash
    if ($actual -ne $sha256) {
        Remove-Item $zip
        throw "SHA-256 mismatch for $zip (expected $sha256, got $actual)"
    }
    Expand-Archive -Path $zip -DestinationPath $libDir -Force
}

# 4. Build
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path $vswhere)) {
    throw 'Visual Studio was not found. Install Visual Studio 2022 with the "Desktop development with C++" workload.'
}
$msbuild = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
    -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
if (-not $msbuild) { throw 'No Visual Studio with the C++ tools (MSVC x64) was found.' }
Write-Host "Building with $msbuild"
Invoke-Native 'MSBuild' {
    & $msbuild (Join-Path $src 'openrct2.sln') /t:Build /p:Configuration=Release /p:Platform=x64 `
        /p:IsSolutionBuild=true /m /nologo /v:minimal
}

# 5. Package
$versionHeader = Get-Content (Join-Path $src 'src\openrct2\Version.h') -Raw
$version = [regex]::Match($versionHeader, '#define OPENRCT2_MOD_MANAGER_VERSION "([^"]+)"').Groups[1].Value
if (-not $version) { throw 'OPENRCT2_MOD_MANAGER_VERSION not found in Version.h (were the patches applied?)' }
$name = "openrct2modmanager-v$version-openrct2-$OpenRCT2Tag-windows-x64"
$stage = Join-Path $OutDir $name
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force (Join-Path $stage 'data\language') | Out-Null

$exe = Join-Path $src 'bin\openrct2.exe'
Copy-Item $exe $stage
$bytes = [IO.File]::ReadAllBytes($exe)
$peHeader = [BitConverter]::ToInt32($bytes, 0x3C)
$bytes[$peHeader + 0x5C] = 3 # IMAGE_SUBSYSTEM_WINDOWS_CUI
$bytes[$peHeader + 0x5D] = 0
[IO.File]::WriteAllBytes((Join-Path $stage 'openrct2.com'), $bytes)
Copy-Item (Join-Path $src 'data\language\*') (Join-Path $stage 'data\language')
Copy-Item (Join-Path $repoRoot 'docs\release-readme.txt') (Join-Path $stage 'modmanager-readme.txt')
Copy-Item (Join-Path $repoRoot 'LICENSE') (Join-Path $stage 'modmanager-licence.txt')

$zipOut = Join-Path $OutDir "$name.zip"
if (Test-Path $zipOut) { Remove-Item $zipOut }
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipOut
$hash = (Get-FileHash $zipOut -Algorithm SHA256).Hash.ToLower()
Write-Host "Done: $zipOut"
Write-Host "SHA-256: $hash"
