# ============================================================================
#  packaging/portable/build_portable_zip.ps1
#
#  Assemble a clean, self-contained Windows portable Sunshine ZIP archive
#  from the local build tree, with privacy-screen assets and service scripts.
#
#  SECURITY:
#    Private runtime files (credentials/, sunshine_state.json, sunshine.log*,
#    *.pem) are NEVER included in the output archive.
#
#  Usage:
#    .\packaging\portable\build_portable_zip.ps1 [-BuildDir build] [-OutDir dist] [-Strip]
# ============================================================================
param(
    [string]$BuildDir = "",
    [string]$OutDir = "",
    [string]$MsysBin = "C:\msys64\ucrt64\bin",
    [switch]$Strip
)

$ErrorActionPreference = 'Stop'

$portableAssets = $PSScriptRoot
$repoRoot = (Resolve-Path (Join-Path $portableAssets "..\..")).Path

if ([string]::IsNullOrWhiteSpace($BuildDir)) {
    $BuildDir = Join-Path $repoRoot "build"
} elseif (-not [System.IO.Path]::IsPathRooted($BuildDir)) {
    $BuildDir = Join-Path $repoRoot $BuildDir
}

if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $repoRoot "dist"
} elseif (-not [System.IO.Path]::IsPathRooted($OutDir)) {
    $OutDir = Join-Path $repoRoot $OutDir
}

$srcAssetsWin = Join-Path $repoRoot "src_assets\windows"
$stageDir     = Join-Path $OutDir "sunshine-privacy-portable"
$zipPath      = Join-Path $OutDir "sunshine-privacy-portable-win64.zip"
$zlibDll      = Join-Path $MsysBin "zlib1.dll"
$pcre2Dll     = Join-Path $MsysBin "libpcre2-16-0.dll"
$stripExe     = Join-Path $MsysBin "strip.exe"

if (-not (Test-Path (Join-Path $BuildDir "sunshine.exe"))) { throw "sunshine.exe not found in $BuildDir" }
if (-not (Test-Path $zlibDll))  { throw "zlib1.dll not found at $zlibDll" }
if (-not (Test-Path $pcre2Dll)) { throw "libpcre2-16-0.dll not found at $pcre2Dll" }

Write-Host "=== [1/6] Cleaning staging directory ===" -ForegroundColor Cyan
if (Test-Path $stageDir) { Remove-Item $stageDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stageDir | Out-Null
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

Write-Host "=== [2/6] Copying binaries and runtime DLLs ===" -ForegroundColor Cyan
Copy-Item (Join-Path $BuildDir "sunshine.exe") (Join-Path $stageDir "sunshine.exe")
Copy-Item $zlibDll  (Join-Path $stageDir "zlib1.dll")
Copy-Item $pcre2Dll (Join-Path $stageDir "libpcre2-16-0.dll")

$toolsDir = Join-Path $stageDir "tools"
New-Item -ItemType Directory -Force -Path $toolsDir | Out-Null
foreach ($tool in @("sunshinesvc.exe", "audio-info.exe", "dxgi-info.exe")) {
    $toolPath = Join-Path $BuildDir "tools\$tool"
    if (Test-Path $toolPath) {
        Copy-Item $toolPath (Join-Path $toolsDir $tool)
        Write-Host "  + tools/$tool"
    }
}

if ($Strip) {
    if (-not (Test-Path $stripExe)) { throw "strip.exe not found at $stripExe" }
    Write-Host "=== [2.5/6] Stripping debug symbols ===" -ForegroundColor Cyan
    $bins = @(
        (Join-Path $stageDir "sunshine.exe"),
        (Join-Path $toolsDir "sunshinesvc.exe"),
        (Join-Path $toolsDir "dxgi-info.exe"),
        (Join-Path $toolsDir "audio-info.exe")
    ) | Where-Object { Test-Path $_ }
    & $stripExe --strip-debug --strip-unneeded $bins
}

Write-Host "=== [3/6] Copying assets and shaders ===" -ForegroundColor Cyan
$assetDst = Join-Path $stageDir "assets"
New-Item -ItemType Directory -Force -Path $assetDst | Out-Null
Get-ChildItem (Join-Path $BuildDir "assets") -Force -ErrorAction SilentlyContinue | ForEach-Object {
    if ($_.Name -eq "shaders") { return }
    Copy-Item $_.FullName (Join-Path $assetDst $_.Name) -Recurse -Force
}
$shaderSrc = Join-Path $srcAssetsWin "assets\shaders"
if (Test-Path $shaderSrc) {
    Copy-Item $shaderSrc (Join-Path $assetDst "shaders") -Recurse -Force
}

Write-Host "=== [4/6] Copying upstream helper scripts ===" -ForegroundColor Cyan
$scriptsSrc = Join-Path $srcAssetsWin "misc"
if (Test-Path $scriptsSrc) {
    Copy-Item $scriptsSrc (Join-Path $stageDir "scripts") -Recurse -Force
}

Write-Host "=== [5/6] Copying portable launchers, wallpaper, and clean default config ===" -ForegroundColor Cyan
foreach ($f in @(
    "privacy_wallpaper.png",
    "install_sunshine_service.bat",
    "restart_sunshine_service.bat",
    "uninstall_sunshine_service.bat",
    "run-sunshine.bat",
    "run-console.bat",
    "start-hidden.vbs",
    "README.txt"
)) {
    Copy-Item (Join-Path $portableAssets $f) (Join-Path $stageDir $f) -Force
}

$configDst = Join-Path $stageDir "config"
New-Item -ItemType Directory -Force -Path $configDst | Out-Null
Copy-Item (Join-Path $portableAssets "sunshine.conf.example") (Join-Path $configDst "sunshine.conf.example") -Force

# Clean default apps.json & sunshine.conf
$defaultApps = Join-Path $assetDst "apps.json"
if (Test-Path $defaultApps) {
    Copy-Item $defaultApps (Join-Path $configDst "apps.json") -Force
}
@"
gamepad_driver = vigembus
locale = zh
privacy_block_input = false
privacy_hide_cursor = true
privacy_lock_on_disable = true
privacy_lock_on_disconnect = true
privacy_screen_enabled = true
privacy_screen_fallback_rgb = 0x000000
privacy_screen_image = privacy_wallpaper.png
privacy_settle_delay_ms = 250
"@ | Set-Content -Path (Join-Path $configDst "sunshine.conf") -Encoding UTF8

Write-Host "=== [6/6] Packaging ZIP archive ===" -ForegroundColor Cyan
Compress-Archive -Path $stageDir -DestinationPath $zipPath -CompressionLevel Optimal
$sizeMB = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
Write-Host "[+] Created $zipPath ($sizeMB MB)" -ForegroundColor Green
