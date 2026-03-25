param([Parameter(Mandatory)]$InputFile, [int]$Part = 1, [switch]$Display)


function Day2-Part1 {
	
	$minDiff = 1
	$maxDiff = 3
	$reports = @{
		Good = @()
		Gap = @()
		PosToNeg = @()
		NegToPos = @()
	}

	Get-Content $InputFile | ForEach-Object {
		$levels = [long[]]($_ -split ' ')
		$lastLvl = $null
		$increasing = $null
		$isSafe = $true
		foreach($lvl in $levels) {
			if($null -eq $lastLvl) {
				$lastLvl = $lvl
				continue
			}
			$val = $lvl - $lastLvl
			$absVal = [Math]::Abs($val)
			if($absVal -lt $minDiff -or $absVal -gt $maxDiff) {
				$isSafe = $false
				$reports.Gap += ,$levels
				break
			}
			if($null -eq $increasing) {
				$increasing = $val -gt 0
				$lastLvl = $lvl
				continue
			}
			if($increasing -and $val -lt 0) {
				$isSafe = $false
				$reports.PosToNeg += ,$levels
				break
			}
			if(-not $increasing -and $val -gt 0) {
				$isSafe = $false
				$reports.NegToPos += ,$levels
				break
			}
			$lastLvl = $lvl
		}
		if($isSafe) {
			$reports.Good += ,$levels
		}
	}
	if($Display -and $Part -eq 1) {
		foreach($report in $reports.Good) {
			Write-Host "Safe Levels: [$report]" -ForegroundColor Green
		}
		foreach($report in $reports.Gap) {
			Write-Host "Unsafe Gap Levels: [$report]" -ForegroundColor Red
		}
		foreach($report in $reports.PosToNeg) {
			Write-Host "Unsafe Flip Neg Levels: [$report]" -ForegroundColor Yellow
		}
		foreach($report in $reports.NegToPos) {
			Write-Host "Unsafe Flip Pos Levels: [$report]" -ForegroundColor DarkYellow
		}
		Write-Host "Safe reports: $($reports.Good.Count)"
	}
	$reports
}

function Day2-Part2 {
	$reports = Day2-Part1
	$allBad = @()
	foreach($obj in $reports.Gap,$reports.PosToNeg,$reports.NegToPos) { $allBad += $obj }
	$validReports = @()
	foreach($report in $allBad) {
		# Have numbers with gap of 0 or >3 or flipped direction.
		for($i = 0; $i -lt $report.Count; $i++) {
			$valid = Test-Report ($report | Select-Object -SkipIndex $i)
			if(-not $valid.IsError) { break }
		}
		if(-not $valid.IsError) { $validReports += "[$report] -> [$($valid.Report)]" }
	}
	
	Write-Host "Validated: $($validReports.Count) + Good: $($reports.Good.Count)" -NoNewLine
	Write-Host " = $($validReports.Count + $reports.Good.Count)"
	if($Display) { $validReports | ForEach-Object { Write-Host $_ } }
}

function Test-GapIsValid {
	param($Lvl, $NextLvl, $MinGap, $MaxGap)
	
	$val = [Math]::Abs($Lvl - $NextLvl)
	
	($val -ge $MinGap -and $val -le $MaxGap)
}

function Test-Report {
	param([long[]]$Report)
	
	$ret = @{IsError=$false;Index=$null;Report=$Report}
	if(-not (Test-GapIsValid $Report[0] $Report[1] 1 3)) {
		$ret.IsError = $true
		$ret.Index = 0
		return $ret
	}
	$increasing = ($Report[1] - $Report[0]) -gt 0
	for($i = 1; $i -lt $Report.Count - 1; $i++) {
		$lvl = $Report[$i]
		$nextLvl = $Report[$i+1]
		if(-not (Test-GapIsValid $lvl $nextLvl 1 3) -or
			($increasing -and ($lvl - $nextLvl) -gt 0) -or 
			(-not $increasing -and ($lvl - $nextLvl) -lt 0)) {
			$ret.IsError = $true
			$ret.Index = $i
			break
		}
	}
	
	$ret
}

#----------------------------------------
if($Part -eq 1) { Day2-Part1 }

if($Part -eq 2) { Day2-Part2 }













