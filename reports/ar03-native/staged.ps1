Check-Path
$old=(Resolve-Path '../ar03-p01').Path
$man=Get-Content -Raw "$old/manifest.json"|ConvertFrom-Json
if((Get-FileHash "$chan/ref_stream.frm").Hash -ne $man.'green/ref_stream.frm'.sha256){throw 'wrong whole'}
[IO.File]::Move("$chan\ref_stream.frm","$priv\whole.frm")
[IO.File]::Move("$sf\subject.txt","$priv\whole.txt")
$src="$old/restored/ref_stream.frm"
if((Get-FileHash $src).Hash -ne $man.'restored/ref_stream.frm'.sha256){throw 'wrong staged'}
$buf=[IO.File]::ReadAllBytes($src)
$stream="$chan\ref_stream.frm"
$f=[IO.File]::Open($stream,'CreateNew','Write','ReadWrite')
try{$f.Write($buf,0,839);$f.Flush()}finally{$f.Dispose()}
Add-Probe S ReplaySplit
Start-Sleep -Milliseconds 1800
"staged first size=$((Get-Item $stream).Length) journal=$((Get-Item "$sf\subject.txt").Length)"
$f=[IO.File]::Open($stream,'Append','Write','ReadWrite')
try{$f.Write($buf,839,$buf.Length-839);$f.Flush()}finally{$f.Dispose()}
Start-Sleep -Milliseconds 1500
Get-Content "$sf\subject.txt" -Tail 5
Get-Content "$sf\subject.txt" | Select-String 'POLL ' | Select-Object -First 3 | ForEach-Object Line
if((Get-FileHash $stream).Hash -ne $man.'restored/ref_stream.frm'.sha256){throw 'changed'}
Copy-Item -LiteralPath "$sf\subject.txt" -Destination "$priv\staged.txt"
