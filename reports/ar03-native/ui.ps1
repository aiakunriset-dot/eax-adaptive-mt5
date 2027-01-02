$ErrorActionPreference='Stop'
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$priv=(Resolve-Path ../../../eax-ar03-p01d-bindings).Path
$pair=(Resolve-Path ../../../eax-ar03-p01-disposable).Path
$ids=@{}
Get-Content "$priv/lifecycle.jsonl" | ForEach-Object { $v=$_ | ConvertFrom-Json; if($v.start){$ids[$v.role]=$v.pid} }
function Confirm-Target($role){
    $proc=Get-Process -Id $ids[$role]
    if($proc.Path -ne "$pair\$role\terminal64.exe"){throw 'wrong process'}
}
function Get-Roots($role){
    Confirm-Target $role
    $cond=[Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::ProcessIdProperty,[int]$ids[$role])
    [Windows.Automation.AutomationElement]::RootElement.FindAll([Windows.Automation.TreeScope]::Children,$cond)
}
function Show-Roots($role){
    foreach($w in (Get-Roots $role)){
        $c=$w.Current
        "$role $($c.NativeWindowHandle) $($c.ClassName) $($c.ControlType.ProgrammaticName) $($c.Name.Substring(0,[Math]::Min(55,$c.Name.Length)))"
    }
}

function Get-Items($el,$type){
    $c=[Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::ControlTypeProperty,[Windows.Automation.ControlType]::$type)
    $el.FindAll([Windows.Automation.TreeScope]::Descendants,$c)
}
function Main-Root($role){ Get-Roots $role | Where-Object {$_.Current.ClassName -eq 'MetaQuotes::MetaTrader::5.00'} }
function Show-Tree($role){foreach($x in (Get-Items (Main-Root $role) 'TreeItem')){ $x.Current.Name }}

function Dialogs($role){(Main-Root $role).FindAll([Windows.Automation.TreeScope]::Children,[Windows.Automation.Condition]::TrueCondition) | Where-Object {$_.Current.ClassName -eq '#32770'}}
function Press-UI($item){ $item.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke() }
function Find-Service($role,$name){
    $top=Get-Items (Main-Root $role) 'TreeItem' | Where-Object {$_.Current.Name -eq 'Services'} | Select-Object -First 1
    $top.GetCurrentPattern([Windows.Automation.ExpandCollapsePattern]::Pattern).Expand()
    if($name){Get-Items $top 'TreeItem' | Where-Object {$_.Current.Name -eq $name} | Select-Object -First 1}
}

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class ScopedUI {
 [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
 [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
 [DllImport("user32.dll")] public static extern bool ScreenToClient(IntPtr h, ref POINT p);
 [StructLayout(LayoutKind.Sequential)] public struct POINT {public int X;public int Y;}
}
"@
function Tree-Key($role,$name,$key,$child=$false){
 $node=Find-Service $role $name
 if($child){$node=Get-Items $node TreeItem | Select-Object -First 1}
 if(!$node -or $node.Current.ProcessId -ne $ids[$role]){throw 'target'}
 $node.GetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern).Select()
 $tree=$node
 while($tree.Current.ClassName -ne 'SysTreeView32'){$tree=[Windows.Automation.TreeWalker]::RawViewWalker.GetParent($tree)}
 $h=$tree.Current.NativeWindowHandle
 if($key -eq 0){
  $rect=$node.Current.BoundingRectangle
  $loc=[IntPtr](([int]($rect.Top+8) -shl 16) + [int]($rect.Left+12))
  [ScopedUI]::PostMessage($h,123,$h,$loc)
 }else{
  [ScopedUI]::PostMessage($h,256,$key,1)
  [ScopedUI]::PostMessage($h,257,$key,1)
 }
}
function Show-Menu($role){
 foreach($w in (Get-Roots $role)){
   if($w.Current.ClassName -ne 'MetaQuotes::MetaTrader::5.00'){Get-Items $w MenuItem | ForEach-Object {$_.Current.Name}}
 }
}

function Invoke-MenuItem($role,$name){
 $popup=Get-Roots $role | Where-Object {$_.Current.ClassName -eq '#32768'}
 for($w=0;(!$popup) -and ($w -lt 20);$w++){Start-Sleep -Milliseconds 100; $popup=Get-Roots $role | Where-Object {$_.Current.ClassName -eq '#32768'}}
 if(!$popup){throw 'missing menu'}
 $button=Get-Items $popup MenuItem | Where-Object {$_.Current.Name -eq $name}
 if(!$button -or !$button.Current.IsEnabled -or $button.Current.ProcessId -ne $ids[$role]){throw "no menu action $name"}
 Press-UI $button
}
function Select-Menu($role,$name,$action){
 if(Dialogs $role){throw 'modal already open'}
 [void](Tree-Key $role $name 0)
 Start-Sleep -Milliseconds 160
 Invoke-MenuItem $role $action
}

function Confirm-Service($role,$name){
 $dlg=Dialogs $role | Where-Object {$_.Current.Name -eq $name}
 if(!$dlg){throw "no dialog $name"}
 $allow=Get-Items $dlg CheckBox | Where-Object {$_.Current.Name -eq 'Allow Algo Trading'}
 if(!$allow -or $allow.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Current.ToggleState -ne 'Off'){throw 'trade posture'}
 $btn=Get-Items $dlg Button | Where-Object {$_.Current.Name -eq 'OK' -and $_.Current.AutomationId -eq '1'}
 if(!$btn -or $btn.Current.ProcessId -ne $ids[$role]){throw 'OK'}
 Press-UI $btn
 "$role $name allow=0"
}
function Add-Probe($role,$name){
 Select-Menu $role $name 'Add Service'
 for($i=0;$i -lt 40;$i++){Start-Sleep -Milliseconds 100; if(Dialogs $role){break}}
 Confirm-Service $role $name
}

$chan="$pair\private\AppData\Roaming\MetaQuotes\Terminal\Common\Files\EAX_AR03_A0_R2S"
$sf="$pair\S\MQL5\Files"
$rf="$pair\R\MQL5\Files"
function Check-Path {
 foreach($role in 'S','R'){
  Confirm-Target $role
  $lines=Get-Content "$pair/$role/MQL5/Files/path.txt" -Encoding Unicode
  if($lines[0] -cne "$pair\private\AppData\Roaming\MetaQuotes\Terminal\Common" -or $lines[1] -cne "$pair\$role" -or $lines[2] -ne '100'){throw 'guard'}
 }
}
function Copy-Pinned($source,$dest,$hash){
 if((Test-Path $dest) -or (Get-FileHash -LiteralPath $source).Hash -ne $hash){throw "pin or collision $([IO.Path]::GetFileName($dest))"}
 [IO.File]::Copy($source,$dest,$false)
 if((Get-FileHash -LiteralPath $dest).Hash -ne $hash){throw 'copy'}
}

$pairs=Get-Content "$priv/extra.json" -Raw | ConvertFrom-Json
function Start-Pair($label){
 Check-Path
 $v=$pairs.$label
 $run=$v.run
 $gate="$chan\$($run)_start.frm"
 if((Test-Path $gate) -or (Test-Path "$chan\$($run)_ref.frm")){throw 'preexisting'}
 if($label -eq '35'){Add-Probe S CS35}else{Add-Probe S "BS$label"}
 for($i=0;$i -lt 80 -and !(Test-Path $gate);$i++){Start-Sleep -Milliseconds 50}
 if(!(Test-Path $gate)){throw "no gate $label"}
 $marker=[IO.File]::ReadAllText($gate)
 if(!$marker.StartsWith("@A0V2|TYPE=GATE|ROLE=S|RUN=$run|EPOCH=$($v.epoch)|HOST=") -or !$marker.EndsWith([char]10)){throw 'gate mismatch'}
 if($label -eq '22'){ Add-Probe R DR22 }else{Add-Probe R "BR$label"}
}
function Status-Pair($label){
 $run=$pairs.$label.run
 $trace="$sf\$($run)_subject.frm"
 if(Test-Path $trace){
   $last=Get-Content -LiteralPath $trace -Tail 1
   "$label "+($last -replace 'P01D_[0-9A-F]{32}','[binding]')
 }
 foreach($role in 'S','R'){
  Get-Content "$pair\$role\MQL5\Logs\20270103.log" -Encoding Unicode -Tail 8 | Select-String 'result=|ABORT|END run|FAIL|partial_aborted|PARTIAL_HARD_STOP' | ForEach-Object {$_.Line -replace 'P01D_[0-9A-F]{32}','[binding]'}
 }
}

function Batch-Pair([string[]]$labels){
 foreach($label in $labels){
    Start-Pair $label
    Start-Sleep -Milliseconds 2250
    $r=$pairs.$label.run
    if(Test-Path "$sf\$($r)_subject.frm"){ (Get-Content "$sf\$($r)_subject.frm" -Tail 1 -ErrorAction SilentlyContinue) -replace $r,'ID' }
 }
}

function Disable-Probe($role,$name){
 $parent=Find-Service $role $name
 $node=Get-Items $parent TreeItem | Where-Object {$_.Current.Name -eq $name}
 if(!$node){return}
 [void](Tree-Key $role $name 0 $true)
 Start-Sleep -Milliseconds 200
 Invoke-MenuItem $role 'Remove'
 for($i=0;$i -lt 25;$i++){
    Start-Sleep -Milliseconds 100
    $w=Dialogs $role
    if($w){break}
 }
 $t=(Get-Items $w Text).Current.Name
 if($t -ne "Do you really want to delete service '$name'?"){throw "unexpected confirmation $t"}
 Press-UI (Get-Items $w Button | Where-Object {$_.Current.Name -eq 'Yes'})
 Start-Sleep -Milliseconds 300
 "disabled $role $name"
}

function Disable-All($role){
    Confirm-Target $role
    $names=@(Get-Content "$pair\$role\logs\20270103.log" -Encoding Unicode | ForEach-Object {if($_ -match "Services\s+service '([A-Za-z0-9]+)' started"){$Matches[1]}})
    foreach($name in $names){
       if($name -notmatch '^(P01Path|ReplayWhole|ReplaySplit|SnapshotProbe[23]|[ABCD][SR]\d\d)$'){throw 'foreign service'}
       if($name -eq 'SnapshotProbe2'){continue}
       $node=Find-Service $role $name
       if(!$node){throw 'missing'}
       if($node.GetCurrentPattern([Windows.Automation.ExpandCollapsePattern]::Pattern).Current.ExpandCollapseState -eq 'Collapsed'){
          $node.GetCurrentPattern([Windows.Automation.ExpandCollapsePattern]::Pattern).Expand()
       }
       Disable-Probe $role $name
    }
}
