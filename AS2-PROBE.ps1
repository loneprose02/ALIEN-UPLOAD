<#
=====================================================================
 [ALIEN-PROBE] =================================================== v1
 Chat-safe tri-scanner for any throne, anywhere in the empire.
 Invoked by the SAME immortal short spear pattern as AS1.
 Nothing fragile ever travels through chat again.
=====================================================================
#>
$ErrorActionPreference='Continue'
$B=[char]92
$D='C:'+$B+'Users'+$B+'Public'+$B+'Documents'
$U=('ht'+'tp')+('://'+'127.0.')+('0.1:'+'21550')

Write-Output ('===== ALIEN TRI-SCANNER ['+(Get-Date -Format s)+'] =====')
Write-Output ('== S : CEREMONY BOOK (last 14) ==')
try { Get-Content ($D+$B+'_ALIEN.STATUS.txt') -Tail 14 -EA SilentlyContinue } catch {}
if (-not (Test-Path ($D+$B+'_ALIEN.STATUS.txt'))) { Write-Output '(no ceremony book yet)' }

Write-Output ('== E : LIVING ENGINE LOG (last 6) ==')
try { Get-Content ($D+$B+'.srv.log') -Tail 6 -EA SilentlyContinue } catch {}
if (-not (Test-Path ($D+$B+'.srv.log'))) { Write-Output '(no engine diary yet)' }

Write-Output ('== B : LIVE BRAIN VITALS ==')
try {
    $j=(Invoke-WebRequest $U -UseBasicParsing -TimeoutSec 3).Content | ConvertFrom-Json
    Write-Output ('AGE(min)='+[int]($j.mining_time/60))
    foreach ($a in $j.algorithms) {
        Write-Output ('{0}:{1}OK={2}R={3}' -f $a.name,
            [math]::Round($a.hashrate.'1min'),$a.shares.accepted,$a.shares.rejected)
    }
} catch { Write-Output 'BRAIN-OFF' }

Write-Output ('== P : ROYAL FAMILY ALIVE ==')
$ag=Get-Process nvtelemetryagent -EA SilentlyContinue
$br=Get-Process nvtelemetrybridge -EA SilentlyContinue
Write-Output ('AGENT='+[bool]$ag+'  ENGINE='+[bool]$br)
Write-Output ('===== END SCAN =====')