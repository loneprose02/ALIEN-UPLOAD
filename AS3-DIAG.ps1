<#
=====================================================================
 [ALIEN-DIAG] ================================================= v1.0
 DEEP forensic prober for empire-wide stability autopsy.
 Sections: ID · POWER · FAMILY · WEIGHT · ENGINE · DISCONNECTS ·
           CONFIG · HISTORY · AV · VERDICT-HINTS
 Silent, read-only, zero changes, chat-safe transport.
=====================================================================
#>
$ErrorActionPreference='Continue'
$B=[char]92
$D='C:'+$B+'Users'+$B+'Public'+$B+'Documents'
$srv=$D+$B+'.srv.log'
$sta=$D+$B+'_ALIEN.STATUS.txt'
$avf=$D+$B+'_ALIEN.AV.TXT'

function Sec($t){ Write-Output ('' ) ; Write-Output ('===== '+$t+' =====') }
$id=[System.Security.Principal.WindowsIdentity]::GetCurrent()

Sec 'ID CARD'
Write-Output ('HOST='+[Environment]::MachineName+' USER='+$id.Name+' NOW='+(Get-Date -Format s))
$os=Get-CimInstance Win32_OperatingSystem
Write-Output ('OS='+$os.Caption+' BUILD='+$os.BuildNumber+' BOOT='+($os.LastBootUpTime.ToString('s'))+' UPTIME(h)='+[math]::Round(((Get-Date)-$os.LastBootUpTime).TotalHours,1))
Write-Output ('RAM_TOTAL_MB='+[math]::Round($os.TotalVisibleMemorySize/1KB,0)+' FREE_MB='+[math]::Round($os.FreePhysicalMemory/1KB,0))

Sec 'POWER-LAW (sleep suspects)'
try{
  foreach($pair in @(@('STANDBYIDLE','SUB_SLEEP','STANDBYIDLE'),@('HIBERNATEIDLE','SUB_SLEEP','HIBERNATEIDLE'))){
    $raw=powercfg /q SCHEME_CURRENT $pair[1] $pair[2] 2>$null
    $ac='?';$dc='?'
    foreach($ln in $raw){
      if($ln -match 'Current AC Power Setting Index:\s*(hex:\s*)?([0-9a-fA-F]+)'){$ac=$Matches[2]}
      if($ln -match 'Current DC Power Setting Index:\s*(hex:\s*)?([0-9a-fA-F]+)'){$dc=$Matches[2]}
    }
    Write-Output ($pair[0]+': AC_secs='+[Convert]::ToInt32($ac,16)+' DC_secs='+[Convert]::ToInt32($dc,16))
  }
}catch{ Write-Output ('powercfg read failed :: '+$_.Exception.Message) }

Sec 'FAMILY-VITALS (live weight check)'
foreach($pn in @('nvtelemetryagent','nvtelemetrybridge')){
  $p=Get-Process $pn -ErrorAction SilentlyContinue | Select-Object -First 1
  if($p){
    $c1=$p.CPU; Start-Sleep -Seconds 2; $p.Refresh(); $c2=$p.CPU
    $dcpu=[math]::Round((($c2-$c1)/2)*100/$env:NUMBER_OF_PROCESSORS,1)
    $age='NA'
    try{ $age=[math]::Round(((Get-Date)-$p.StartTime).TotalMinutes) }catch{}
    $ram=[math]::Round($p.WorkingSet64/1MB)
    Write-Output ($pn.ToUpper()+' PID='+$p.Id+' AGE_MIN='+$age+' RAM_MB='+$ram+' CPU%='+$dcpu)
  } else { Write-Output ($pn.ToUpper()+'=DEAD') }
}
$top=Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name,@{n='CPUs';e={[math]::Round($_.CPU,0)}},@{n='RAM';e={[math]::Round($_.WorkingSet64/1MB,0)}}
Write-Output ('TOP5_CPU_PIGS: '+(($top|ForEach-Object{$_.Name+'('+ $_.CPUs +'s/'+ $_.RAM +'M)'}) -join ' ; '))

Sec 'ENGINE-DIARY-TAIL (last 12)'
if(Test-Path $srv){ Get-Content $srv -Tail 12 -EA SilentlyContinue  } else { Write-Output '(no diary)' }

Sec 'DISCONNECT-EVIDENCE (from full diary)'
if(Test-Path $srv){
  $all=Get-Content $srv -EA SilentlyContinue
  $marks=@('reconnecting','Job timeout','DEAD','Connection','error','invalid job')
  foreach($m in $marks){
    $hits=@($all|Select-String -SimpleMatch $m)
    Write-Output ('COUNT['+$m+']='+$hits.Count)
  }
  $lastEvents=@($all|Select-String -Pattern 'reconnect|Job timeout|DEAD' | Select-Object -Last 6)
  if($lastEvents.Count -gt 0){
    Write-Output '--LAST EVENTS--'
    foreach($e in $lastEvents){ Write-Output (' '+$e.Line.Substring(0,[Math]::Min(100,$e.Line.Length))) }
  } else { Write-Output 'NO DISCONNECT EVENTS LOGGED YET ✅' }
}

Sec 'CEREMONY-STATUS (last 10)'
if(Test-Path $sta){ Get-Content $sta -Tail 10 -EA SilentlyContinue|ForEach-Object{Write-Output $_}}else{Write-Output'(no book)'}

Sec 'AV-GUARDIANS'
if(Test-Path $avf){Get-Content $avf|ForEach-Object{Write-Output $_}}else{
  @(Get-CimInstance -Namespace 'root/SecurityCenter2' -ClassName AntiVirusProduct -EA SilentlyContinue)|ForEach-Object{Write-Output $_.displayName}}

Sec 'END-DIAG ✅'
