# Actual Android screen recording only. Use a clean test device/profile and dummy accounts.
param(
 [Parameter(Mandatory=$true)][ValidatePattern('^[A-Za-z0-9_.:-]+$')][string]$Serial,
 [Parameter(Mandatory=$true)][ValidateSet('Vendor','Customer')][string]$Role,
 [Parameter(Mandatory=$true)][ValidateSet('Start','Pause','Finish')][string]$Action,
 [string]$Title='', [string]$Caption='Actual running application; dummy test data.'
)
$ErrorActionPreference='Stop'
$taskRoot=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$taskAdb=Join-Path $env:LOCALAPPDATA 'Android/Sdk/platform-tools/adb.exe'
$taskOut=Join-Path $taskRoot 'build/software-walkthrough/manual'
New-Item -ItemType Directory -Force $taskOut|Out-Null
$taskManifest=Join-Path $taskOut "$Role.json"
$taskState=if(Test-Path -LiteralPath $taskManifest){Get-Content -LiteralPath $taskManifest -Raw|ConvertFrom-Json}else{[pscustomobject]@{role=$Role;serial=$Serial;active=$null;chapters=@()}}
if($taskState.serial -ne $Serial){throw 'Manifest belongs to another test device. Use a separate output directory.'}
function SaveTaskState { $taskState|ConvertTo-Json -Depth 8|Set-Content -LiteralPath $taskManifest -Encoding UTF8 }
if($Action -eq 'Start') {
 if($taskState.active){throw 'Pause the current chapter before starting another.'}
 $taskExisting=& $taskAdb -s $Serial shell pidof screenrecord 2>$null
 if($taskExisting){throw 'Another screen recording is active; it will not be stopped.'}
 if(!$Title){throw 'Supply a chapter title describing the actual screen/action.'}
 $taskIndex=$taskState.chapters.Count+1
 $taskRemote="/sdcard/supplybiz-$Role-$taskIndex.mp4"
 $taskHost=Join-Path $taskOut "$Role-$taskIndex.mp4"
 $taskProcess=Start-Process -FilePath $taskAdb -ArgumentList @('-s',$Serial,'shell','screenrecord','--bit-rate','6000000','--time-limit','180',$taskRemote) -WindowStyle Hidden -PassThru
 Start-Sleep -Seconds 1
 $taskRecorder=(& $taskAdb -s $Serial shell pidof screenrecord).Trim()
 if($taskRecorder -notmatch '^\d+$'){throw 'A single native recorder did not start.'}
 $taskState.active=[pscustomobject]@{title=$Title;caption=$Caption;remote=$taskRemote;file=$taskHost;recorderPid=$taskRecorder;adbPid=$taskProcess.Id;started=(Get-Date).ToUniversalTime().ToString('o')}
 SaveTaskState
 Write-Output 'Recording actual Android screen. Pause BEFORE typing any OTP/password or opening private banking/KYC fields. Maximum chapter: 180 seconds.'
} elseif($Action -eq 'Pause') {
 if(!$taskState.active){throw 'There is no active chapter.'}
 $taskChapter=$taskState.active
 $taskCurrent=& $taskAdb -s $Serial shell pidof screenrecord 2>$null
 if($taskCurrent -and ($taskCurrent.Trim() -eq $taskChapter.recorderPid)){& $taskAdb -s $Serial shell kill -2 $taskChapter.recorderPid|Out-Null;Start-Sleep -Seconds 2}
 & $taskAdb -s $Serial pull $taskChapter.remote $taskChapter.file|Out-Null
 if($LASTEXITCODE -ne 0){throw 'Device transport/capture failed. No video completion recorded.'}
 & $taskAdb -s $Serial shell rm $taskChapter.remote|Out-Null
 $taskState.chapters+=@($taskChapter);$taskState.active=$null;SaveTaskState
 Write-Output 'Chapter saved. Private code entry may now be performed OFF recording; resume with Start only after the code screen is gone.'
} else {
 if($taskState.active){throw 'Pause the last chapter first.'}
 if($taskState.chapters.Count -eq 0){throw 'No actual footage exists; no placeholder video will be created.'}
 & python (Join-Path $PSScriptRoot 'finalize_native.py') $taskManifest
 if($LASTEXITCODE -ne 0){throw 'Encoding/verification failed; no completion claim.'}
}
