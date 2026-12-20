#Requires -Version 7.3
[CmdletBinding()]
param(
    [ValidateSet('psvr2', 'quest3')]
    [string]$Headset = 'psvr2',

    [ValidateRange(320, 4096)]
    [int]$RenderWidth,

    [ValidateRange(240, 4096)]
    [int]$RenderHeight,

    [ValidateRange(30, 500)]
    [int]$RefreshRate = 90,

    [ValidateRange(0, 200)]
    [int]$IpdMm = 64,

    [switch]$Preview
)

$ErrorActionPreference = 'Stop'
if (-not $env:OPENXR_SIMULATOR_ROOT) {
    throw 'Run with mise exec from the openxr-simulator skill directory.'
}
$manifest = Join-Path $env:OPENXR_SIMULATOR_ROOT 'openxr_simulator.json'
foreach ($file in @($manifest, (Join-Path $env:OPENXR_SIMULATOR_ROOT 'openxr_simulator.dll'))) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Missing OpenXR Simulator runtime file: $file"
    }
}

if ($PSBoundParameters.ContainsKey('RenderWidth') -xor $PSBoundParameters.ContainsKey('RenderHeight')) {
    throw 'Specify both -RenderWidth and -RenderHeight, or neither.'
}
# Zero selects the profile's panel size. PS VR2 uses its SteamVR target instead.
if ($Headset -eq 'psvr2' -and -not $RenderWidth) {
    $RenderWidth = 3400
    $RenderHeight = 3468
}

$settings = [ordered]@{
    headset_profile = $Headset.ToLowerInvariant()
    render_width = $RenderWidth
    render_height = $RenderHeight
    ipd_mm = $IpdMm
    preview_fps = if ($Preview) { $RefreshRate } else { 0 }
}
$dir = [IO.Directory]::CreateTempSubdirectory('simxr-')
try {
    $settings | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dir.FullName 'settings.json') -Encoding utf8NoBOM
    [ordered]@{
        XR_RUNTIME_JSON = $manifest
        SIMXR_DATA_DIR = $dir.FullName
        SIMXR_AUTOMATION_ONLY = if ($Preview) { '0' } else { '1' }
        OPENXR_SIM_REFRESH_HZ = [string]$RefreshRate
    } | ConvertTo-Json -Compress
} catch {
    $dir.Delete($true)
    throw
}
