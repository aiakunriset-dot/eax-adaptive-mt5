param([string]$Scenario='Observer',[string]$Fault='S_NONE')
Set-Location $PSScriptRoot
$ErrorActionPreference='Stop'
if([Security.Principal.WindowsIdentity]::GetCurrent().Name -notlike '*\CodexSandboxOffline'){throw 'offline only'}
$editor=Join-Path $env:ProgramFiles 'Afterprime MT5 Terminal\MetaEditor64.exe'
if((Get-FileHash $editor).Hash -ne '197dc3a0bf13409832efc229530c9d834e8259c75ea31adbdf989901fb704b01'){throw 'compiler mismatch'}
$dst=Join-Path $env:TEMP ('EAX-P01D-S-'+[guid]::NewGuid().ToString('N'))
python -B -I -c "import pathlib,sys,runpy; runpy.run_path('staging.py')['bind'](pathlib.Path(sys.argv[1]),sys.argv[2],sys.argv[3])" $dst $Scenario $Fault
if($LASTEXITCODE -ne 0){throw 'binding'}
Copy-Item -LiteralPath $editor, '.\SubjectDelta.mq5', '.\reference\AR03A0FrameV2.mqh' -Destination $dst
$target=Join-Path $dst 'SubjectDelta.mq5'
$compiler=Join-Path $dst 'MetaEditor64.exe'
if((Get-FileHash $compiler).Hash -ne (Get-FileHash $editor).Hash){throw 'compiler pin'}
$dst
$job=Start-Process -FilePath $compiler -WorkingDirectory $dst -ArgumentList @('/portable',('/compile:"'+$target+'"'),'/log') -WindowStyle Hidden -Wait -PassThru
"CLI return "+$job.ExitCode
Get-Content -Encoding Unicode "$dst\SubjectDelta.log" | Select-String 'error|warning|Result' | ForEach-Object Line
if(-not (Select-String -Quiet -Encoding Unicode -Path "$dst\SubjectDelta.log" -SimpleMatch 'Result: 0 errors, 0 warnings,')){throw 'compiler diagnostics'}
Get-FileHash "$dst\SubjectDelta.ex5" | Format-Table Hash
