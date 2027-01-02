# Read-only. No launch, profile, account or firewall changes.
$ErrorActionPreference = 'Stop'
$offline = ([Security.Principal.NTAccount]"$env:COMPUTERNAME\CodexSandboxOffline").Translate([Security.Principal.SecurityIdentifier])
$identity = [Security.Principal.WindowsIdentity]::GetCurrent().User
"launcher_offline=" + ($offline.Value -eq $identity.Value)
$hostRecord = Get-Content -Raw "$PSScriptRoot/../ar03-p01/host.json" | ConvertFrom-Json
$rules = Get-NetFirewallRule -PolicyStore ActiveStore -Enabled True -Direction Outbound -Action Block
foreach ($expected in $hostRecord.filters) {
    $found = @($rules | Where-Object DisplayName -EQ $expected.name)
    if ($found.Count -ne 1) { throw 'filter inventory' }
    $rule = $found[0]
    $ports = $rule | Get-NetFirewallPortFilter
    $acl = ($rule | Get-NetFirewallSecurityFilter).LocalUser
    if ($acl -ne "O:LSD:(A;;CC;;;$($offline.Value))" -or
        ($rule.EnforcementStatus -join ' ') -ne $expected.active -or
        $rule.Profile -ne $expected.profile -or
        ($rule | Get-NetFirewallApplicationFilter).Program -ne $expected.app -or
        (($rule | Get-NetFirewallAddressFilter).RemoteAddress -join ',') -ne $expected.ip -or
        $ports.Protocol -ne $expected.protocol -or
        ($ports.RemotePort -join ',') -ne $expected.port) { throw 'filter mismatch' }
    "matches_baseline=" + $expected.name
}
$ag = Get-Content -Raw "$PSScriptRoot/reference/ag_ref_delta_attestation.json" | ConvertFrom-Json
foreach ($item in $ag.compiled_reference_services.PSObject.Properties) {
    $file = Get-Item -LiteralPath "$env:TEMP\EAX-AR03-P01-DELTA-AG-RefBuild\$($item.Name).ex5"
    if ($file.Length -ne $item.Value.ex5_bytes -or
        (Get-FileHash -LiteralPath $file.FullName).Hash -ne $item.Value.ex5_sha256) { throw 'build mismatch' }
    "pinned_build=" + $item.Name
}
if ($offline.Value -ne $identity.Value) { throw 'BLOCK launching identity outside pinned outbound rules' }
'Identity match alone cannot grant dispatch'
