. "$PSScriptRoot\termination.ps1"
Confirm-Termination
$env:PYTHONDONTWRITEBYTECODE='1'
python -B -I "$PSScriptRoot\deny.py" remove
if($LASTEXITCODE -ne 0){throw 'WFP cleanup failed'}
& "$PSScriptRoot\isolate.ps1" -Phase Cleanup
if(!$?){throw 'rule cleanup failed'}
