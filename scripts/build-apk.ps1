# Automated APK Build Script for ANSAL Agent Workspace
param (
    [string]$AndroidSdk = "D:\Android\SDK",
    [string]$BuildToolsVersion = "36.0.0",
    [string]$TargetSdk = "35"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$AndroidDir = Join-Path $Root "android"
$AppDir = Join-Path $AndroidDir "app"
$BuildDir = Join-Path $AppDir "build"
$BuildTools = Join-Path $AndroidSdk "build-tools\$BuildToolsVersion"
$PlatformJar = Join-Path $AndroidSdk "platforms\android-$TargetSdk\android.jar"

Write-Host "==> 1. Syncing latest web assets..." -ForegroundColor Cyan
node (Join-Path $PSScriptRoot "sync-assets.js")

if (!(Test-Path $BuildDir)) {
    New-Item -ItemType Directory -Path $BuildDir -Force | Out-Null
}

$ClassesDir = Join-Path $BuildDir "classes"
$CompiledResDir = Join-Path $BuildDir "compiled-res"
$RDir = Join-Path $BuildDir "r"
foreach ($dir in @($ClassesDir, $CompiledResDir, $RDir)) {
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
}

Write-Host "==> 2. Compiling resources with AAPT2..." -ForegroundColor Cyan
$ResDir = Join-Path $AppDir "src\main\res"
& (Join-Path $BuildTools "aapt2.exe") compile --dir $ResDir -o $CompiledResDir

Write-Host "==> 3. Linking resources and generating R.java..." -ForegroundColor Cyan
$Manifest = Join-Path $AppDir "src\main\AndroidManifest.xml"
$Assets = Join-Path $AppDir "src\main\assets"
$UnalignedApk = Join-Path $BuildDir "app-unaligned.apk"
$FlatFiles = Get-ChildItem (Join-Path $CompiledResDir "*.flat") | ForEach-Object { $_.FullName }
& (Join-Path $BuildTools "aapt2.exe") link -I $PlatformJar --manifest $Manifest -A $Assets -o $UnalignedApk --java $RDir $FlatFiles

Write-Host "==> 4. Compiling Java sources with javac..." -ForegroundColor Cyan
$JavaSources = @(Get-ChildItem (Join-Path $AppDir "src\main\java") -Filter "*.java" -Recurse | ForEach-Object { $_.FullName })
$RSources = @(Get-ChildItem $RDir -Filter "*.java" -Recurse | ForEach-Object { $_.FullName })
$AllSources = $JavaSources + $RSources
& javac -cp $PlatformJar -d $ClassesDir $AllSources

Write-Host "==> 5. Converting bytecode to DEX with D8..." -ForegroundColor Cyan
$ClassFiles = Get-ChildItem $ClassesDir -Filter "*.class" -Recurse | ForEach-Object { $_.FullName }
& (Join-Path $BuildTools "d8.bat") --lib $PlatformJar --output $BuildDir $ClassFiles

Write-Host "==> 6. Adding classes.dex to APK package..." -ForegroundColor Cyan
Push-Location $BuildDir
try {
    jar -uf $UnalignedApk classes.dex
} finally {
    Pop-Location
}

Write-Host "==> 7. Aligning APK with zipalign..." -ForegroundColor Cyan
$OutputApk = Join-Path $BuildDir "ANSAL-Agent-debug.apk"
if (Test-Path $OutputApk) { Remove-Item $OutputApk -Force }
& (Join-Path $BuildTools "zipalign.exe") -v -p 4 $UnalignedApk $OutputApk | Out-Null

Write-Host "==> 8. Signing APK with apksigner..." -ForegroundColor Cyan
$Keystore = Join-Path $AndroidDir "debug.keystore"
if (!(Test-Path $Keystore)) {
    keytool -genkey -v -keystore $Keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
}
& (Join-Path $BuildTools "apksigner.bat") sign --ks $Keystore --ks-pass pass:android --ks-key-alias androiddebugkey --key-pass pass:android $OutputApk
& (Join-Path $BuildTools "apksigner.bat") verify --verbose $OutputApk

Write-Host "`nSUCCESS! Built signed APK at: $OutputApk" -ForegroundColor Green
