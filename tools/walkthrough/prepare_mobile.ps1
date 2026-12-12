param([Parameter(Mandatory=$true)][ValidatePattern('^[A-Za-z0-9_.:-]+$')][string]$Serial)
$ErrorActionPreference='Stop'
$taskRoot=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$taskBuild=Join-Path $taskRoot 'build/software-walkthrough'
$taskConfig=Get-Content (Join-Path $taskRoot 'apps/mobile/config/dev.json') -Raw|ConvertFrom-Json
$taskConfig.API_BASE_URL='http://127.0.0.1:18790/api/v1'
$taskConfig|ConvertTo-Json|Set-Content (Join-Path $taskBuild 'mobile-usb-config.json') -Encoding UTF8
$taskAdb=Join-Path $env:LOCALAPPDATA 'Android/Sdk/platform-tools/adb.exe'
& $taskAdb -s $Serial reverse tcp:18790 tcp:18790
if($LASTEXITCODE -ne 0){throw 'A connected authorized TEST Android device is required.'}
Push-Location (Join-Path $taskRoot 'apps/mobile')
try {
 $env:FLUTTER_ROOT='C:/flutter'
 & C:/flutter/bin/cache/dart-sdk/bin/dart.exe C:/flutter/bin/cache/flutter_tools.snapshot build apk --debug --flavor dev -t lib/main_dev.dart --dart-define-from-file=../../build/software-walkthrough/mobile-usb-config.json --no-pub *> (Join-Path $taskBuild 'usb-build.log')
 if($LASTEXITCODE -ne 0){throw 'USB demo APK build failed; inspect the local build log.'}
 & $taskAdb -s $Serial install -r build/app/outputs/flutter-apk/app-dev-debug.apk
 if($LASTEXITCODE -ne 0){throw 'Demo APK installation failed.'}
 & $taskAdb -s $Serial shell monkey -p in.supplybiz.mobile.dev -c android.intent.category.LAUNCHER 1|Out-Null
} finally {Pop-Location}
Write-Output 'Actual application installed for the isolated API via USB reverse. No package data was cleared. Use only a clean test device/profile and dummy accounts.'
