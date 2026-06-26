# Final claude-notify sound: "1337" as a short, legato, soft inharmonic FM motif.
# Microtonal digit map f(d)=220*2^(d/5); FM ratio sqrt(2) (variant A).
# Shorter + quieter per Daniel's tuning. Purely algorithmic => no copyright.
# Re-run this to regenerate claude-pling.wav.

$sr = 44100
$root = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$OUT = Join-Path $root 'claude-pling.wav'

function FreqForDigit([int]$d){ return 220.0 * [math]::Pow(2.0, $d/5.0) }

function Add-FmNote([double[]]$buf,[double]$fc,[double]$startSec,[double]$dur,[double]$ratio,[double]$idx,[double]$amp) {
  $start=[int]($startSec*$sr); $len=[int]($dur*$sr)
  $aDecay=5.0/$dur; $iDecay=6.5/$dur
  $wc=2*[math]::PI*$fc; $wm=2*[math]::PI*$fc*$ratio
  for ($i=0; $i -lt $len; $i++){
    $j=$start+$i; if ($j -ge $buf.Length){ break }
    $t=$i/[double]$sr
    $aEnv=[math]::Exp(-$aDecay*$t); $iEnv=$idx*[math]::Exp(-$iDecay*$t)
    $buf[$j]+=$amp*$aEnv*[math]::Sin($wc*$t+$iEnv*[math]::Sin($wm*$t))
  }
}

$digits="1337"
$ratio=1.414; $idx=2.5
$step=0.034; $dur=0.17; $lastDur=0.24   # shorter
$loudness=0.55                          # quieter (peak target)

$last=$digits.Length-1
$totalSec=($digits.Length-1)*$step + $lastDur + 0.02
$buf=New-Object 'double[]' ([int]($totalSec*$sr)+1)
for ($i=0; $i -lt $digits.Length; $i++){
  $d=[int]([string]$digits[$i]); $fc=FreqForDigit $d
  $nd= if ($i -eq $last){$lastDur}else{$dur}
  Add-FmNote $buf $fc ($i*$step) $nd $ratio $idx 1.0
}

$peak=0.0; foreach($v in $buf){ $a=[math]::Abs($v); if($a -gt $peak){$peak=$a} }
if ($peak -lt 1e-9){ $peak=1.0 }; $gain=$loudness/$peak

$ms=New-Object System.IO.MemoryStream; $bw=New-Object System.IO.BinaryWriter($ms)
$db=$buf.Length*2
$bw.Write([byte[]][char[]]'RIFF'); $bw.Write([int](36+$db)); $bw.Write([byte[]][char[]]'WAVE')
$bw.Write([byte[]][char[]]'fmt '); $bw.Write([int]16); $bw.Write([int16]1); $bw.Write([int16]1)
$bw.Write([int]$sr); $bw.Write([int]($sr*2)); $bw.Write([int16]2); $bw.Write([int16]16)
$bw.Write([byte[]][char[]]'data'); $bw.Write([int]$db)
foreach($v in $buf){ $s=[int]([math]::Round($v*$gain*32767)); if($s -gt 32767){$s=32767}; if($s -lt -32768){$s=-32768}; $bw.Write([int16]$s) }
$bw.Flush(); [System.IO.File]::WriteAllBytes($OUT,$ms.ToArray()); $bw.Dispose(); $ms.Dispose()
Write-Host "wrote $OUT ($([math]::Round($buf.Length/$sr,3))s)"
