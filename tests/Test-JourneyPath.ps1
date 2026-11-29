$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..' 'JourneyPath' 'JourneyPath.psd1') -Force
$script:fail = 0
function Check([string]$name, [bool]$ok) { if ($ok) { "ok   $name" } else { "FAIL $name"; $script:fail++ } }
function Throws([scriptblock]$b) { try { & $b | Out-Null; $false } catch { $true } }
function ThrowsMatch([scriptblock]$b, [string]$pattern) { try { & $b | Out-Null; $false } catch { $_.Exception.Message -match $pattern } }
$csv = Join-Path $PSScriptRoot '..' 'sample.csv'
$tmp = [System.IO.Path]::GetTempPath()
$f = Join-Path $tmp 'jp_t.csv'

# README example, by hand. 8 journeys, J1..J5 converted, J6..J8 not.
# Touches converted: J1 3, J2 3, J3 2, J4 1, J5 3 = 12 -> 12 / 5 = 2.4. Not converted: J6 2, J7 1, J8 3 = 6 -> 6 / 3 = 2.0.
# Conversion 5 / 8 = 62.5%. Single touch converted: J4 only -> 1 / 5 = 20.0%.
# First touches: Alpha (J1, J2) 2, Beta (J3, J5) 2, Delta (J4) 1. Last touches: Gamma (J1, J2, J3, J5) 4, Delta (J4) 1.
# Paths: Alpha > Beta > Gamma 2; then 1 each: Beta > Delta > Gamma, Beta > Gamma, Delta (alphabetical; the first three are shown).
# J1 is listed with steps 2, 1, 3 in the file, so this also proves the steps are sorted.
$r = Get-JourneyPath -Path $csv
Check '8 journeys, 5 converted, 62.5%' ($r.Journeys -eq 8 -and $r.Converted -eq 5 -and $r.ConversionRatePercent -eq 62.5)
Check 'average touches converted 2.4' ($r.AvgTouchesConverted -eq 2.4)
Check 'average touches not converted 2.0' ($r.AvgTouchesNotConverted -eq 2.0)
Check 'single-touch share 20.0' ($r.SingleTouchSharePercent -eq 20.0)
Check 'first touches Alpha 2, Beta 2, Delta 1' ((($r.FirstTouches | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ',') -eq 'Alpha=2,Beta=2,Delta=1')
Check 'last touches Gamma 4, Delta 1' ((($r.LastTouches | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ',') -eq 'Gamma=4,Delta=1')
Check 'paths: tie order is alphabetical, steps are sorted' ((($r.Paths | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ';') -eq 'Alpha > Beta > Gamma=2;Beta > Delta > Gamma=1;Beta > Gamma=1')
Check 'report has the path line' ($r.Report -match '2  Alpha > Beta > Gamma')

# No converted journeys: n/a, not an error
"journey_id,step,channel,converted`nA,1,X,no`nA,2,Y,NO" | Set-Content $f
$z = Get-JourneyPath -Path $f
Check 'no converted journeys: 0.0% and n/a' ($z.Converted -eq 0 -and $z.ConversionRatePercent -eq 0 -and $null -eq $z.AvgTouchesConverted -and $z.Report -match 'Average touches, converted: n/a')
Check 'converted value is case-insensitive' ($z.AvgTouchesNotConverted -eq 2.0)

# Errors
"journey_id,step,channel,converted`nA,1,X,yes`nA,2,Y,no" | Set-Content $f
Check 'mixed converted values name the journey' (ThrowsMatch { Get-JourneyPath -Path $f } "journey 'A' has mixed")
"journey_id,step,channel,converted`nA,1,X,yes`nA,1,Y,yes" | Set-Content $f
Check 'duplicate step names the journey' (ThrowsMatch { Get-JourneyPath -Path $f } "row 2: journey 'A' repeats step 1")
"journey_id,step,channel,converted`nA,first,X,yes" | Set-Content $f
Check 'bad step names the row' (ThrowsMatch { Get-JourneyPath -Path $f } 'row 1: bad step')
"journey_id,step,channel,converted`nA,1.5,X,yes" | Set-Content $f
Check 'decimal step rejected' (Throws { Get-JourneyPath -Path $f })
"journey_id,step,channel,converted`nA,1,X,maybe" | Set-Content $f
Check 'bad converted names the row' (ThrowsMatch { Get-JourneyPath -Path $f } 'row 1: bad converted')
"journey_id,step,channel,converted`nA,1,,yes" | Set-Content $f
Check 'empty channel rejected' (ThrowsMatch { Get-JourneyPath -Path $f } 'empty channel')
"journey_id,step,channel`nA,1,X" | Set-Content $f
Check 'missing column named' (ThrowsMatch { Get-JourneyPath -Path $f } 'missing column: converted')
"journey_id,step,channel,converted" | Set-Content $f
Check 'header only rejected' (Throws { Get-JourneyPath -Path $f })
Check 'missing file rejected' (Throws { Get-JourneyPath -Path (Join-Path $tmp 'jp_nope.csv') })
Remove-Item $f
if ($script:fail) { exit 1 }
