<#
.SYNOPSIS
    Minecraft Bedrock Unlocker local bootstrap.
#>
param(
    [string]$ResourceDir,
    [string]$MinecraftPath
)

$ErrorActionPreference = 'Stop'

if (-not $ResourceDir) {
    $defaultDist = Join-Path $PSScriptRoot 'dist'
    if (Test-Path -LiteralPath $defaultDist) {
        $ResourceDir = $defaultDist
    }
}

$unlockerScript = Join-Path $PSScriptRoot 'unlocker.ps1'
if (-not (Test-Path -LiteralPath $unlockerScript)) {
    throw "Local unlocker.ps1 not found at $unlockerScript"
}

& $unlockerScript -ResourceDir $ResourceDir -MinecraftPath $MinecraftPath
