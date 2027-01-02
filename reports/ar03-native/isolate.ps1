param([ValidateSet('Before','Apply','Inspect','Cleanup')][string]$Phase='Inspect')
$ErrorActionPreference='Stop'
$base=(Resolve-Path "$PSScriptRoot\..\..\..").Path
$private=Join-Path $base 'eax-ar03-p01d-bindings'
$pair=Join-Path $base 'eax-ar03-p01-disposable'
$pins=Get-Content -Raw "$private\paths.json" | ConvertFrom-Json
$principal=[Security.Principal.WindowsIdentity]::GetCurrent()
if($principal.Name -ne "$env:COMPUTERNAME\Administrator" -or -not $principal.User.Value.EndsWith('-500')){throw 'GUI principal mismatch'}
$state=Join-Path $private 'before2.json'
function Get-PolicyPin {
    $profiles=@(Get-NetFirewallProfile -PolicyStore ActiveStore | Sort-Object Name | Select-Object Name,Enabled,AllowLocalFirewallRules,DefaultInboundAction,DefaultOutboundAction)
    if($profiles.Count -ne 3 -or ($profiles | Where-Object { $_.Enabled -ne 'True' -or $_.AllowLocalFirewallRules -ne 'True' })){throw 'profile inactive'}
    $ids=@(Get-NetFirewallRule -PolicyStore ActiveStore | Sort-Object Name | ForEach-Object {"$($_.Name)/$($_.Enabled)/$($_.Direction)/$($_.Action)"})
    $hash=[BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes(($ids -join '|')))).Replace('-','')
    [ordered]@{profiles=$profiles; inventory=$hash; count=$ids.Count}
}
function Confirm-Paths {
    foreach($role in 'S','R'){
        $path=Join-Path $pair "$role\terminal64.exe"
        if($pins.paths.$role -cne $path -or (Get-FileHash -LiteralPath $path).Hash -ne 'fd9bbf7214ed3583c49af6816f243ff68245c1754e054b7a3dfb7b82e544cd82'){throw 'path or pin'}
        $cursor=$path
        while($cursor){
            if((Get-Item -LiteralPath $cursor -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'reparse'}
            $cursor=Split-Path -Parent $cursor
        }
    }
}
function Confirm-Idle {
    $all=@(Get-CimInstance Win32_Process)
    if(!$all.Count){throw 'process inventory unavailable'}
    $term=@($all | Where-Object Name -in 'terminal64.exe','MetaEditor64.exe')
    if(($term | Where-Object { !$_.ExecutablePath -or $_.ExecutablePath.StartsWith($pair,[StringComparison]::OrdinalIgnoreCase) }) -or
        ($all | Where-Object { $_.ExecutablePath -and $_.ExecutablePath.StartsWith($pair,[StringComparison]::OrdinalIgnoreCase) })){throw 'fixture or helper unresolved'}
    $ids=@($term | Sort-Object ProcessId | ForEach-Object { "$($_.ProcessId)@$($_.CreationDate.ToUniversalTime().Ticks)" })
    if(!$ids.Count){throw 'active workload changed'}
    return $ids
}
function Confirm-Codex {
    $hostRecord=Get-Content -Raw "$PSScriptRoot\..\ar03-p01\host.json" | ConvertFrom-Json
    $offline=([Security.Principal.NTAccount]"$env:COMPUTERNAME\CodexSandboxOffline").Translate([Security.Principal.SecurityIdentifier])
    $rules=Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -Direction Outbound -Action Block
    foreach($expected in $hostRecord.filters){
        $found=@($rules | Where-Object DisplayName -EQ $expected.name)
        if($found.Count -ne 1){throw 'Codex rule inventory'}
        $rule=$found[0]
        $ports=$rule | Get-NetFirewallPortFilter
        if(($rule | Get-NetFirewallSecurityFilter).LocalUser -ne "O:LSD:(A;;CC;;;$($offline.Value))" -or
           ($rule.EnforcementStatus -join ' ') -ne $expected.active -or $rule.Profile -ne $expected.profile -or
           ($rule | Get-NetFirewallApplicationFilter).Program -ne $expected.app -or
           (($rule | Get-NetFirewallAddressFilter).RemoteAddress -join ',') -ne $expected.ip -or
           $ports.Protocol -ne $expected.protocol -or ($ports.RemotePort -join ',') -ne $expected.port){throw 'Codex baseline mismatch'}
    }
}
Confirm-Paths
if($Phase -eq 'Before'){
    if(Test-Path $state){throw 'prior scope'}
    Confirm-Codex
    $before=[ordered]@{prefix=('EAX_O1_P01D_'+[Guid]::NewGuid().ToString('N'));policy=Get-PolicyPin;active=@(Confirm-Idle)}
    $before | ConvertTo-Json -Depth 6 | Set-Content -Encoding ascii -LiteralPath $state
    Get-Content $state
    return
}
$b=Get-Content -Raw $state | ConvertFrom-Json
if($b.prefix -cnotmatch '^EAX_O1_P01D_[a-f0-9]{32}$'){throw 'prefix'}
$defs=@(foreach($role in 'S','R'){
    foreach($dir in 'Outbound','Inbound'){
        foreach($proto in 'Any','TCP','UDP'){
            $name="$($b.prefix)_$($role)_$($dir)_$proto"
            $argsRule=@{Name=$name;DisplayName=$name;Program=(Join-Path $pair "$role\terminal64.exe");Action='Block';Direction=$dir;Enabled='True';Profile='Any';Protocol=$proto}
            if($proto -ne 'Any'){
                $argsRule.RemoteAddress=@('127.0.0.0/8','::/127')
                if($proto -eq 'TCP'){$argsRule.RemotePort='1-65535'}
            }
            $argsRule
        }
    }
})
if($Phase -eq 'Apply'){
    if((Get-PolicyPin).inventory -ne $b.policy.inventory -or (Compare-Object $b.active @(Confirm-Idle))){throw 'pre-state changed'}
    Confirm-Codex
    foreach($d in $defs){
        $marker=Join-Path $private ($d.Name+'.owned')
        if((Test-Path $marker) -or (Get-NetFirewallRule -Name $d.Name -ErrorAction SilentlyContinue)){throw 'collision'}
        $r=New-NetFirewallRule @d -PolicyStore PersistentStore -ErrorAction Stop
        if($r.Name -ne $d.Name){throw 'create'}
        $r.Name | Set-Content -LiteralPath $marker -Encoding ascii
        "created $($r.Name)"
    }
}
if($Phase -eq 'Cleanup'){
    $active=@(Confirm-Idle)
    if(Test-Path "$private\dispatch.started"){. "$PSScriptRoot\termination.ps1"; Confirm-Termination}
    foreach($d in $defs){
        $marker=Join-Path $private ($d.Name+'.owned')
        if(!(Test-Path $marker)){continue}
        if((Get-Content $marker) -cne $d.Name){throw 'ownership'}
        $rule=Get-NetFirewallRule -Name $d.Name -PolicyStore PersistentStore
        if($rule.Action -ne 'Block' -or ($rule|Get-NetFirewallApplicationFilter).Program -ne $d.Program){throw 'rule changed'}
        $rule | Remove-NetFirewallRule
        "removed $($d.Name)"
    }
    Confirm-Codex
    $after=Get-PolicyPin
    if(($after | ConvertTo-Json -Depth 6 -Compress) -ne ($b.policy | ConvertTo-Json -Depth 6 -Compress)){throw 'policy mismatch'}
    if(Compare-Object $b.active $active){throw 'active change'}
    "POLICY_RECONCILED $($after.inventory) CODEX_UNCHANGED ACTIVE_UNCHANGED"
    return
}
foreach($d in $defs){
    $r=Get-NetFirewallRule -Name $d.Name -PolicyStore ActiveStore
    $app=$r | Get-NetFirewallApplicationFilter
    $port=$r | Get-NetFirewallPortFilter
    $addr=$r | Get-NetFirewallAddressFilter
    $security=$r | Get-NetFirewallSecurityFilter
    if($r.Action -ne 'Block' -or $r.Direction -ne $d.Direction -or $r.Enabled -ne 'True' -or
       $r.Profile -ne 'Any' -or $r.EnforcementStatus -notcontains 'Enforced' -or
       $app.Program -ne $d.Program -or $security.LocalUser -ne 'Any' -or $port.Protocol -ne $d.Protocol){throw 'rule scope'}
    "$($d.Name) $($r.EnforcementStatus -join ',') local=$($addr.LocalAddress) remote=$($addr.RemoteAddress) ports=$($port.RemotePort) user=$($security.LocalUser)"
}
