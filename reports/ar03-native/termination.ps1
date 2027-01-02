function Confirm-Termination {
    $ErrorActionPreference='Stop'
    $priv=(Resolve-Path "$PSScriptRoot\..\..\..\eax-ar03-p01d-bindings").Path
    $journal=Get-Content "$priv\lifecycle.jsonl" | ForEach-Object { $_ | ConvertFrom-Json }
    if(!$journal[-1].finished -or @($journal | Where-Object start).Count -ne 2){throw 'no signed-off monitor end'}
    $ps=@(Get-CimInstance Win32_Process)
    if(!$ps.Count){throw 'unknown process state'}
    foreach($role in 'S','R'){
        $records=@($journal | Where-Object role -eq $role)
        if($records.Count -ne 2 -or !$records[0].start -or $records[0].job_limit -ne 1 -or !$records[0].child_restricted -or
           $records[0].pid -ne $records[1].pid -or $records[1].exit -ne 0 -or $records[1].total -ne 1 -or $records[1].active -ne 0){throw 'job not clear'}
        $num=$records[0].pid
        if($ps | Where-Object { $_.ProcessId -eq $num -or $_.ParentProcessId -eq $num }){throw 'PID or child present'}
        "CLEAR role=$role pid=$num exit=0 job_total=1 job_active=0 children=0"
    }
}
