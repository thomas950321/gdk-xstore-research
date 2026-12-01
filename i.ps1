<#
.SYNOPSIS
    Local entrypoint for Minecraft Bedrock Unlocker.
#>
param(
    [string]$ResourceDir,
    [string]$MinecraftPath
)

$ErrorActionPreference = 'Stop'
$installScript = Join-Path $PSScriptRoot 'install.ps1'
if (-not (Test-Path -LiteralPath $installScript)) {
    throw "Local install.ps1 not found at $installScript"
}
& $installScript @PSBoundParameters
