Check-Path
$old=(Resolve-Path '../ar03-p01').Path
$man=Get-Content -Raw "$old/manifest.json"|ConvertFrom-Json
New-Item -ItemType Directory $chan | Out-Null
Copy-Pinned "$old/ref_red_faults.frm" "$chan\ref_red_faults.frm" $man.'ref_red_faults.frm'.sha256
Copy-Pinned "$old/green/ref_stream.frm" "$chan\ref_stream.frm" $man.'green/ref_stream.frm'.sha256
Copy-Pinned "$env:TEMP\EAX-P01-S\green_P01Subject.ex5" "$pair\S\MQL5\Services\ReplayWhole.ex5" 'f308e4fe6f7059f74812971ec024a3f2364cb2a483d3c15143581255f95bae6a'
Copy-Pinned "$env:TEMP\EAX-P01-S\P01Subject.ex5" "$pair\S\MQL5\Services\ReplaySplit.ex5" 'c3b223585389cf6c4ddd048bd8b94105daf46810ff1adb59673e8621e40fa945'
Select-Menu S P01Path Refresh
Start-Sleep -Milliseconds 600
Show-Tree S
Add-Probe S ReplayWhole
Start-Sleep -Seconds 2
Get-Content "$sf\subject.txt" -Tail 5
