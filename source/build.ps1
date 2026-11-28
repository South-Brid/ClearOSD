param(
    [string]$QtKit = $env:QTDIR,
    [string]$QtTools = "E:\QT\Tools"
)

$ErrorActionPreference = "Stop"
if (-not $QtKit) { $QtKit = Join-Path $env:LOCALAPPDATA "ScreenHelmBuild\Qt" }
$compilerBin = Join-Path $QtTools "mingw1310_64\bin"
$cmake = Join-Path $QtTools "CMake_64\bin\cmake.exe"
$ninja = Join-Path $QtTools "Ninja\ninja.exe"
$buildDirectory = Join-Path $env:TEMP "ScreenHelm-build"
$runtimeDirectory = Join-Path $PSScriptRoot "..\runtime"
$kitVersion = (Get-Item (Join-Path $QtKit "bin\Qt6Core.dll")).VersionInfo.FileVersion
$runtimeVersion = (Get-Item (Join-Path $runtimeDirectory "Qt6Core.dll")).VersionInfo.FileVersion
if ($kitVersion -ne $runtimeVersion) { throw "Qt kit $kitVersion differs from packaged Qt $runtimeVersion." }

$env:Path = "$compilerBin;$QtKit\bin;$($env:Path)"
& $cmake -S $PSScriptRoot -B $buildDirectory -G Ninja `
    -DCMAKE_MAKE_PROGRAM="$($ninja.Replace('\', '/'))" `
    -DCMAKE_BUILD_TYPE=Release `
    -DCMAKE_PREFIX_PATH="$($QtKit.Replace('\', '/'))" `
    -DCMAKE_CXX_COMPILER="$((Join-Path $compilerBin 'g++.exe').Replace('\', '/'))" `
    -DCMAKE_RC_COMPILER="$((Join-Path $compilerBin 'windres.exe').Replace('\', '/'))"
if ($LASTEXITCODE -ne 0) { throw "CMake configure failed ($LASTEXITCODE)" }
& $cmake --build $buildDirectory --parallel
if ($LASTEXITCODE -ne 0) { throw "CMake build failed ($LASTEXITCODE)" }
foreach ($binary in "ScreenHelm.exe", "ClearOSD.exe") {
    Copy-Item -Force (Join-Path $buildDirectory $binary) $runtimeDirectory
}
Write-Host "Build complete: $(Resolve-Path $runtimeDirectory)\ScreenHelm.exe"
