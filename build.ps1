# Builds the debug APK using the locally installed JDK 17 + portable Gradle 8.7.
# Run this in a normal PowerShell window (double-click-friendly).
$ErrorActionPreference = 'Stop'

$env:JAVA_HOME = "C:\Program Files\Microsoft\jdk-17.0.20.8-hotspot"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

$gradle  = "D:\_DEV\tools\gradle-8.7\bin\gradle.bat"
$project = "D:\_DEV\MalwareMonitor"

Write-Host "Building Malware Monitor (debug)..." -ForegroundColor Cyan
& $gradle -p $project assembleDebug --console=plain

$apk = Join-Path $project "app\build\outputs\apk\debug\app-debug.apk"
if (Test-Path $apk) {
    Write-Host "`nBUILD OK -> $apk" -ForegroundColor Green
    Write-Host "Tell Claude it's built; it will install and launch it on the phone." -ForegroundColor Green
} else {
    Write-Host "`nBuild finished but APK not found. Check the output above." -ForegroundColor Yellow
}
