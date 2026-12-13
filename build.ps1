<#
.SYNOPSIS
    One-command build for LotusHat: native C++ engine + C# WPF shell.

.DESCRIPTION
    Finds Visual Studio, enters the matching native tools environment (this is
    what the CMake presets need and what a plain PowerShell is missing), builds
    the engine with CMake, then builds the shell with dotnet and copies the
    engine DLLs next to LotusHat.exe.

    Run it from an ORDINARY PowerShell window — it sets up the compiler
    environment itself, so you do NOT need the "Developer"/"Native Tools" prompt.

.EXAMPLE
    .\build.ps1
        Release x64 build.

.EXAMPLE
    .\build.ps1 -Clean -Run
        Wipe previous output, rebuild from scratch, then launch the app.

.EXAMPLE
    .\build.ps1 -Arch x86
        32-bit build (for injecting into 32-bit targets).
#>
[CmdletBinding()]
param(
    [ValidateSet('x64', 'x86')] [string]$Arch = 'x64',
    [ValidateSet('Release', 'Debug')] [string]$Config = 'Release',
    [switch]$Clean,
    [switch]$Run
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

function Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

# --- 1. Locate Visual Studio and enter its x64/x86 native tools environment ---
Step "Locating Visual Studio"
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path $vswhere)) {
    $vswhere = Join-Path $env:ProgramFiles 'Microsoft Visual Studio\Installer\vswhere.exe'
}
if (-not (Test-Path $vswhere)) {
    throw "vswhere.exe not found. Install Visual Studio 2022 with the 'Desktop development with C++' workload."
}

# -prerelease so preview/Insiders VS installs are found too.
$vsPath = & $vswhere -latest -prerelease -products * `
    -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
    -property installationPath
if (-not $vsPath) {
    throw "No Visual Studio with the C++ tools was found. In the VS Installer, add the 'Desktop development with C++' workload."
}
Write-Host "    $vsPath"

$devShellModule = Join-Path $vsPath 'Common7\Tools\Microsoft.VisualStudio.DevShell.dll'
Import-Module $devShellModule
$devArch = if ($Arch -eq 'x64') { 'amd64' } else { 'x86' }
Enter-VsDevShell -VsInstallPath $vsPath -SkipAutomaticLocation `
    -DevCmdArguments "-arch=$devArch -host_arch=amd64" | Out-Null
Write-Host "    environment: $Arch"

Push-Location $root
try {
    # --- 1b. Git is required: CMake uses it to fetch the C++ libraries ---
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw @"
Git is not installed (or not on PATH), and CMake needs it to download the C++
libraries (spdlog, nlohmann-json, CLI11, GoogleTest) on first configure.

Install Git for Windows: https://git-scm.com/download/win
Then close this window, open a new PowerShell, cd back here, and re-run build.ps1.
"@
    }

    # --- 2. Native engine (CMake + Ninja) ---
    $buildDir = Join-Path $root "build\$Arch"
    if ($Clean -and (Test-Path $buildDir)) {
        Step "Cleaning $buildDir"
        Remove-Item -Recurse -Force $buildDir
    }

    Step "Configuring the native engine (first run downloads dependencies)"
    cmake --preset $Arch
    if ($LASTEXITCODE) { throw "CMake configure failed." }

    Step "Building the native engine ($Arch $Config)"
    cmake --build --preset "$Arch-$($Config.ToLower())"
    if ($LASTEXITCODE) { throw "Native build failed." }

    # --- 3. C# WPF shell (dotnet) ---
    $shellProj = Join-Path $root 'src\shell\LotusHat.Shell\LotusHat.Shell.csproj'
    $shellDir = Split-Path $shellProj
    if ($Clean) {
        Step "Cleaning shell obj/bin"
        Remove-Item -Recurse -Force (Join-Path $shellDir 'obj'), (Join-Path $shellDir 'bin') -ErrorAction SilentlyContinue
    }

    Step "Building the C# shell"
    $nativeBin = Join-Path $root "build\$Arch\bin\$Config"
    dotnet build $shellProj -c $Config -p:Platform=$Arch "-p:NativeBinDir=$nativeBin"
    if ($LASTEXITCODE) { throw "Shell build failed." }

    # --- 4. Report / launch ---
    $exe = Join-Path $shellDir "bin\$Arch\$Config\net10.0-windows\LotusHat.exe"
    if (-not (Test-Path $exe)) {
        $exe = Join-Path $shellDir "bin\$Config\net10.0-windows\LotusHat.exe"
    }
    Step "Build complete"
    Write-Host "    $exe" -ForegroundColor Green
    if ($Run) {
        if (Test-Path $exe) { Start-Process $exe } else { Write-Warning "Could not find the built exe to run." }
    }
}
finally {
    Pop-Location
}
