# OloomAmooz (علوم‌آموز) — One-Click Windows Setup & APK Build Script
# Run in PowerShell:
#   powershell -ExecutionPolicy Bypass -File .\scripts\setup_and_build_apk.ps1
# Optional Supabase flags:
#   -SupabaseUrl "https://YOUR_PROJECT.supabase.co" -SupabaseAnonKey "YOUR_ANON_KEY"

param(
    [string]$SupabaseUrl = "",
    [string]$SupabaseAnonKey = ""
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$MobileDir = Join-Path $ProjectRoot "mobile_app"

Write-Host "=== OloomAmooz Windows APK Builder ===" -ForegroundColor Cyan

# Check Flutter
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "[!] Flutter is not installed or not in PATH." -ForegroundColor Yellow
    Write-Host "Download Flutter SDK from: https://docs.flutter.dev/get-started/install/windows/mobile"
    Write-Host "Or use the cloud GitHub Actions workflow in .github\workflows\build_apk.yml (no PC install needed!)."
    exit 1
}

Set-Location $MobileDir

# Ensure Gradle wrapper & launcher resources exist while preserving custom manifest
if (-not (Test-Path "android\gradlew.bat")) {
    Write-Host "[*] Generating Android Gradle wrapper & launcher icons..." -ForegroundColor Cyan
    $manifestBak = Join-Path $env:TEMP "oloom_manifest.xml"
    Copy-Item "android\app\src\main\AndroidManifest.xml" $manifestBak -Force
    flutter create . --platforms=android --org ir.oloomamooz --project-name oloom_amooz
    Copy-Item $manifestBak "android\app\src\main\AndroidManifest.xml" -Force
}

Write-Host "[*] Running flutter pub get..." -ForegroundColor Cyan
flutter pub get

Write-Host "[*] Running flutter analyze..." -ForegroundColor Cyan
flutter analyze --no-fatal-infos --no-fatal-warnings

if ($SupabaseUrl -and $SupabaseAnonKey) {
    Write-Host "[*] Building connected release APK (with Supabase)..." -ForegroundColor Green
    flutter build apk --release `
        --dart-define="SUPABASE_URL=$SupabaseUrl" `
        --dart-define="SUPABASE_ANON_KEY=$SupabaseAnonKey"
} else {
    Write-Host "[*] Building offline-first release APK..." -ForegroundColor Green
    flutter build apk --release
}

$apkPath = Join-Path $MobileDir "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apkPath) {
    $mb = [math]::Round((Get-Item $apkPath).Length / 1MB, 2)
    Write-Host ""
    Write-Host "[OK] APK Ready! ($mb MB)" -ForegroundColor Green
    Write-Host "Path: $apkPath" -ForegroundColor Cyan
} else {
    Write-Host "[!] Build finished but APK not found at expected path." -ForegroundColor Red
    exit 1
}
