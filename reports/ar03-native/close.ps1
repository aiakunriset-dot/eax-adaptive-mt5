foreach($role in 'S','R'){
    Confirm-Target $role
    if(Dialogs $role){throw 'modal'}
    $roots=Main-Root $role
    if($roots.Current.ProcessId -ne $ids[$role]){throw 'PID'}
    $logs=Get-Content "$pair\$role\logs\20270103.log" -Encoding Unicode
    foreach($line in $logs){
        if($line -match "Services\s+service '([A-Za-z0-9]+)' started"){
            $name=$Matches[1]
            if(!($logs | Select-String -SimpleMatch "service '$name' stopped")){throw 'service still running'}
        }
    }
    if(![ScopedUI]::PostMessage($roots.Current.NativeWindowHandle,16,0,0)){throw 'close request failed'}
    "WM_CLOSE $role $($ids[$role])"
}
Start-Sleep -Seconds 4
Get-Content "$priv/lifecycle.jsonl" -Tail 5
