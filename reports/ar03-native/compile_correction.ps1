param([switch]$Resume)
$ErrorActionPreference='Stop'
if([Security.Principal.WindowsIdentity]::GetCurrent().Name -notlike '*\CodexSandboxOffline'){throw 'offline only'}
$base=(Resolve-Path "$PSScriptRoot\..\..\..").Path
$ag=Join-Path $base 'eax-ar03-p01-delta-r2-ag-ref-handoff'
$slots=(Get-Content -Raw "$ag\ag_ref_delta_r2_attestation.json"|ConvertFrom-Json).compiled_run_bound_builds
$out=Join-Path $env:TEMP 'EAX-O1-P01D-S-corrected'
$editor=Join-Path $env:ProgramFiles 'Afterprime MT5 Terminal\MetaEditor64.exe'
if(!$Resume){
if(Test-Path $out){throw 'occupied'}
New-Item -ItemType Directory $out | Out-Null
Copy-Item -LiteralPath $editor -Destination $out
}
$exe=Join-Path $out 'MetaEditor64.exe'
if((Get-FileHash $exe).Hash -ne '197dc3a0bf13409832efc229530c9d834e8259c75ea31adbdf989901fb704b01'){throw 'compiler mismatch'}
$delta=Join-Path $PSScriptRoot '..\ar03-delta'
$manifest=Get-Content -Raw "$delta\manifest.json"|ConvertFrom-Json
foreach($slot in $slots.PSObject.Properties){
    $name=$slot.Name
    if($name -in '01_normal_green','12_neg_prefix'){continue}
    if($name -notmatch '^\d\d_[a-z0-9_]+$'){throw 'slot'}
    $dir=Join-Path $out $name
    if($Resume -and (Test-Path "$dir\SubjectDelta.ex5") -and (Select-String -LiteralPath "$dir\SubjectDelta.log" -Encoding Unicode -SimpleMatch "Result: 0 errors, 0 warnings,")){continue}
    New-Item -ItemType Directory $dir | Out-Null
    Copy-Item -LiteralPath "$ag\private_pairs\$name\S_binding.mqh","$ag\AR03A0FrameV2.mqh","$PSScriptRoot\SubjectDelta.mq5" -Destination $dir
    $target=Join-Path $dir 'SubjectDelta.mq5'
    if((Get-FileHash $target).Hash -ne (Get-FileHash "$PSScriptRoot\SubjectDelta.mq5").Hash -or (Get-FileHash "$dir\S_binding.mqh").Hash -ne $slot.Value.s_binding_sha256 -or (Get-FileHash "$dir\AR03A0FrameV2.mqh").Hash -ne $manifest.'reference/AR03A0FrameV2.mqh'){throw 'inputs'}
    $proc=Start-Process -FilePath $exe -WorkingDirectory $out -ArgumentList @('/portable',('/compile:"'+$target+'"'),'/log') -WindowStyle Hidden -PassThru -Wait
    $result=Select-String -LiteralPath "$dir\SubjectDelta.log" -Encoding Unicode -SimpleMatch 'Result: 0 errors, 0 warnings,'
    if(!$result -or !(Test-Path "$dir\SubjectDelta.ex5")){throw "compiler $name"}
    "$name CLI=$($proc.ExitCode) $($result.Line)"
}
