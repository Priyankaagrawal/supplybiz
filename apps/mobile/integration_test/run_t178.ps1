# T-178: run from apps/mobile after building the credential-free debug pilot APK.
param([string]$Serial = '9a3c2cbb')
$ErrorActionPreference = 'Stop'
$adb = Join-Path $env:LOCALAPPDATA 'Android/Sdk/platform-tools/adb.exe'
$package = 'in.supplybiz.mobile.dev'
$descriptor = Get-Content ../api/build/t178-ready.json -Raw | ConvertFrom-Json
$fixturePath = [IO.Path]::GetFullPath($descriptor.fixtureFile)
$expectedRoot = Join-Path $env:USERPROFILE 'SupplyBizT178'
if ([IO.Path]::GetFileName($fixturePath) -ne 'fixture.json' -or
    [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($fixturePath)) -ne $expectedRoot) {
    throw 'Unexpected private fixture location'
}
$fixture = (Get-Content $fixturePath -Raw | ConvertFrom-Json).T178_FIXTURE | ConvertFrom-Json
$reverseAdded = $false
$installed = $false
$result = 1
foreach ($artifact in @('build/t178-drive.log', 'build/t178-native-response.json')) {
    if (Test-Path $artifact) { Remove-Item -LiteralPath $artifact -Force }
}
$propertiesPath = Join-Path $PWD 'android/local.properties'
$originalProperties = [IO.File]::ReadAllBytes($propertiesPath)
try {
    if (!(Test-Path build/t178-uat-debug.apk) -or !(Test-Path build/t172-main-dev-debug.apk)) {
        throw 'Pilot and normal development APKs are required'
    }
    $existing = & $adb -s $Serial reverse --list
    if ($LASTEXITCODE -ne 0 -or ($existing -match 'tcp:18780')) { throw 'Device/reverse preflight failed' }
    & $adb -s $Serial reverse tcp:18780 tcp:18780 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Reverse failed' }
    $reverseAdded = $true
    $installed = $true # Also restore after an interrupted/partial install.
    & $adb -s $Serial install -r build/t178-uat-debug.apk > build/t178-install.log 2>&1
    if ($LASTEXITCODE -ne 0) { throw 'Pilot install failed' }
    & $adb -s $Serial shell run-as $package mkdir -p files | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Private directory unavailable' }
    # Pipe directly into the app sandbox; never use shared storage or build defines.
    Get-Content $fixturePath -Raw | & $adb -s $Serial shell -T run-as $package tee files/t178-fixture.json > $null
    if ($LASTEXITCODE -ne 0) { throw 'Private fixture delivery failed' }
    & $adb -s $Serial shell run-as $package chmod 600 files/t178-fixture.json | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Private fixture permissions failed' }
    $env:ANDROID_HOME = Join-Path $PWD 'build/t170-sdk'
    $env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
    [IO.File]::WriteAllText($propertiesPath, "sdk.dir=$($env:ANDROID_HOME.Replace('\','/'))`nflutter.sdk=C:/flutter`n")
    $ErrorActionPreference = 'Continue'
    & C:/flutter/bin/flutter.bat drive --debug --no-dds --keep-app-running --flavor dev -d $Serial --target=integration_test/uat_order_journey_test.dart --driver=test_driver/performance_driver.dart --use-application-binary=build/t178-uat-debug.apk --no-pub > build/t178-drive.log 2>&1
    $result = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($result -eq 0) { Copy-Item build/integration_response_data.json build/t178-native-response.json }
} finally {
    $ErrorActionPreference = 'Continue'
    [IO.File]::WriteAllBytes($propertiesPath, $originalProperties)
    if ($installed) {
        & $adb -s $Serial shell am force-stop $package | Out-Null
        if ((& $adb -s $Serial shell pm path $package) -match '^package:') {
            & $adb -s $Serial shell run-as $package rm -f files/t178-fixture.json | Out-Null
        }
        & $adb -s $Serial install -r build/t172-main-dev-debug.apk > build/t178-restore.log 2>&1
        if ($LASTEXITCODE -ne 0) { $result = 1; Write-Warning 'Normal APK restore failed' }
        & $adb -s $Serial shell am force-stop $package | Out-Null
    }
    if ($reverseAdded) {
        & $adb -s $Serial reverse --remove tcp:18780 | Out-Null
        if ($LASTEXITCODE -ne 0) { $result = 1; Write-Warning 'Device reverse cleanup needs verification after reconnect' }
    }
    Invoke-RestMethod -Method Post -Uri http://127.0.0.1:18780/_uat/t178/stop -Headers @{'x-t178-key'=$fixture.capability} | Out-Null
}
exit $result
