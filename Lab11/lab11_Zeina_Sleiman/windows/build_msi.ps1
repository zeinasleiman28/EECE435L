# Builds helloworld.exe with the .NET Framework C# compiler, then
# helloworld_Zeina_Sleiman.msi with WiX Toolset v3 (candle + light).
#
# Usage (from this folder):
#   .\build_msi.ps1                       # WiX on PATH or in default install dir
#   .\build_msi.ps1 -WixDir C:\tools\wix314

param([string]$WixDir = "")

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# 1. Compile the C# application
$csc = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
New-Item -ItemType Directory -Force build | Out-Null
& $csc /nologo /target:exe /platform:x64 /out:build\helloworld.exe HelloWorld.cs
if ($LASTEXITCODE -ne 0) { throw "csc failed" }
Write-Host "Built build\helloworld.exe"
& .\build\helloworld.exe

# 2. Find WiX v3
if (-not $WixDir) {
    $onPath = Get-Command candle.exe -ErrorAction SilentlyContinue
    if ($onPath) { $WixDir = Split-Path $onPath.Source }
    elseif (Test-Path "${env:ProgramFiles(x86)}\WiX Toolset v3.14\bin") {
        $WixDir = "${env:ProgramFiles(x86)}\WiX Toolset v3.14\bin"
    }
    else { throw "WiX v3 not found. Install it or pass -WixDir <folder with candle.exe>." }
}

# 3. Compile (.wxs -> .wixobj) and link (.wixobj -> .msi)
& "$WixDir\candle.exe" -nologo -arch x64 -out build\helloworld.wixobj helloworld.wxs
if ($LASTEXITCODE -ne 0) { throw "candle failed" }
& "$WixDir\light.exe" -nologo -sice:ICE57 -out ..\helloworld_Zeina_Sleiman.msi build\helloworld.wixobj
if ($LASTEXITCODE -ne 0) { throw "light failed" }

Write-Host "Built ..\helloworld_Zeina_Sleiman.msi"
