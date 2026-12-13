[CmdletBinding()]
param(
    # Pass the same non-secret dart-define file used by your current test APK.
    [Parameter(Mandatory = $true)][string]$ConfigFile,
    [string]$FlutterSdk,
    [string]$AndroidSdk,
    [string]$OutputDirectory = 'build/debug-arm64',
    [ValidateRange(1, 64)][int]$GradleWorkers = 2,
    [ValidateRange(1024, 32768)][int]$GradleHeapMb = 2048,
    [switch]$UncompressedNativeLibraries
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$mobileRoot = Join-Path $projectRoot 'apps/mobile'
$configPath = (Resolve-Path -LiteralPath $ConfigFile).Path
$outputPath = if ([IO.Path]::IsPathRooted($OutputDirectory)) {
    $OutputDirectory
} else { Join-Path $projectRoot $OutputDirectory }
New-Item -ItemType Directory -Force -Path $outputPath | Out-Null
$outputPath = (Resolve-Path -LiteralPath $outputPath).Path

# Resolve the installed SDK without invoking flutter.bat's bootstrap/update.
if (!$FlutterSdk) {
    $properties = Join-Path $mobileRoot 'android/local.properties'
    $sdkLine = Get-Content -LiteralPath $properties |
        Where-Object { $_ -match '^flutter.sdk=' } | Select-Object -First 1
    if ($sdkLine) {
        $FlutterSdk = $sdkLine.Substring('flutter.sdk='.Length).Replace('\\', '/')
    } else {
        $FlutterSdk = Split-Path (Split-Path (Get-Command flutter -ErrorAction Stop).Source -Parent) -Parent
    }
}
$dart = Join-Path $FlutterSdk 'bin/cache/dart-sdk/bin/dart.exe'
$flutter = Join-Path $FlutterSdk 'bin/cache/flutter_tools.snapshot'
if (!(Test-Path -LiteralPath $dart) -or !(Test-Path -LiteralPath $flutter)) {
    throw 'An initialized Flutter SDK is required. Supply -FlutterSdk or configure android/local.properties.'
}
if (!(Test-Path -LiteralPath (Join-Path $projectRoot '.dart_tool/package_config.json'))) {
    throw 'Run flutter pub get once from the workspace root before this no-pub build.'
}

$savedAndroidHome = $env:ANDROID_HOME
$savedAndroidRoot = $env:ANDROID_SDK_ROOT
$savedGradleOpts = $env:GRADLE_OPTS
$localProperties = Join-Path $mobileRoot 'android/local.properties'
$savedProperties = [IO.File]::ReadAllBytes($localProperties)
$arguments = @('build', 'apk', '--debug', '--flavor', 'dev', '-t', 'lib/main_dev.dart',
    '--target-platform', 'android-arm64', '--split-per-abi', '--no-pub',
    '--android-gradle-daemon', "--dart-define-from-file=$configPath")
if (!$UncompressedNativeLibraries) {
    $arguments += '--android-project-arg=supplybiz.compactDebugApk=true'
}
$timer = [Diagnostics.Stopwatch]::StartNew()
try {
    if ($AndroidSdk) {
        $sdkPath = (Resolve-Path -LiteralPath $AndroidSdk).Path
        $env:ANDROID_HOME = $sdkPath
        $env:ANDROID_SDK_ROOT = $sdkPath
    }
    # Bound parallel work on development machines; preserve other supplied opts.
    $env:GRADLE_OPTS = "$savedGradleOpts -Dorg.gradle.jvmargs=-Xmx${GradleHeapMb}m -Dorg.gradle.workers.max=$GradleWorkers"
    Push-Location $mobileRoot
    try {
        & $dart $flutter @arguments *> (Join-Path $outputPath 'build.log')
        if ($LASTEXITCODE -ne 0) {
            throw "APK build failed. See $(Join-Path $outputPath 'build.log')"
        }
    } finally { Pop-Location }
    $timer.Stop()
    $sourceApk = Join-Path $mobileRoot 'build/app/outputs/flutter-apk/app-arm64-v8a-dev-debug.apk'
    if (!(Test-Path -LiteralPath $sourceApk)) { throw 'Expected ARM64 debug APK was not produced.' }
    $targetApk = Join-Path $outputPath 'SupplyBiz-dev-arm64-debug.apk'
    Copy-Item -LiteralPath $sourceApk -Destination $targetApk -Force
    $result = [ordered]@{
        apk = $targetApk
        bytes = (Get-Item -LiteralPath $targetApk).Length
        sha256 = (Get-FileHash -LiteralPath $targetApk -Algorithm SHA256).Hash.ToLowerInvariant()
        elapsedSeconds = [Math]::Round($timer.Elapsed.TotalSeconds, 2)
        architecture = 'arm64-v8a'
        buildMode = 'debug'
        compressedNativeLibraries = !$UncompressedNativeLibraries
        configSha256 = (Get-FileHash -LiteralPath $configPath -Algorithm SHA256).Hash.ToLowerInvariant()
    }
    $result | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $outputPath 'build-result.json') -Encoding UTF8
    [PSCustomObject]$result
} finally {
    # Flutter may update local.properties when selecting an SDK. Keep user config.
    [IO.File]::WriteAllBytes($localProperties, $savedProperties)
    $env:ANDROID_HOME = $savedAndroidHome
    $env:ANDROID_SDK_ROOT = $savedAndroidRoot
    $env:GRADLE_OPTS = $savedGradleOpts
}
