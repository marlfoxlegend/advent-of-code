param([string]$InputFile, [switch]$Display, [switch]$Test)

function Build-Matrix {
	param([psobject]$Machine)

	$Matrix = [bigint[][]]::new($Machine.Joltages.Count, $Machine.Buttons.Count + 1)
	# Go by column to so we can just iterate over the buttons.
	$ButtonIndex = 0
	foreach($Button in $Machine.Buttons) {
		foreach($Light in $Button) {
			$Matrix[$Light][$ButtonIndex] = 1
		}
		$ButtonIndex++
	}
	$ButtonIndex = $Matrix[0].Count - 1
	for($i = 0; $i -lt $Machine.Joltages.Count; $i++) {
		$Matrix[$i][$ButtonIndex] = $Machine.Joltages[$i]
	}
	$Matrix
}

function Display-Matrix {
	param([bigint[][]]$Matrix)
	Write-Host '['
	for($i = 0; $i -lt $Matrix.Count; $i++) {
		$ColCount = $Matrix[0].Count
		$s = $Matrix[$i][0..($ColCount - 2)] | ForEach-Object {
			$_.ToString().PadLeft(2)
		}
		$s = $s -join ','
		$s += (' | ' + $Matrix[$i][$ColCount - 1].ToString().PadLeft(2))
		$row = ' [ ' + $s + ' ]'
		Write-Host $row
	}
	Write-Host ']'
}

function Display-Equations {
	param($Equations)

	foreach($eq in $Equations) {
		$constant = $eq.Constant
		$s = "X$($eq.XVar) = $constant"
		foreach($fv in $eq.FreeVars.Keys) {
			$coeff = [long]$eq.FreeVars[$fv]
			$op = $coeff -lt 0 ? ' - ' : ' + '
			if($coeff -eq 1 -or $coeff -eq -1) {
				$s += "{0}X{1}" -f $op, $fv
			} else {
				$coeff = [math]::Abs($coeff)
				$s += "{0}{1}X{2}" -f $op, $coeff, $fv
			}
		}
		Write-Host $s
	}
}

function TransformTo-ReducedRowEchelonForm {
	param([bigint[][]]$Matrix)

	$col = 0
	$pivots = [System.Collections.Generic.Dictionary[int,int]]::new()
	for($row = 0; $row -lt $Matrix.Count; $row++) {
		# First swap with rows containing a nonzero.
		$swap = @($row, $null)
		if($Matrix[$row][$col] -eq 0) {
			# Find row with a 1 in $col.
			$r = $row + 1
			while($r -lt $Matrix.Count) {
				if($Matrix[$r][$col] -ne 0) {
					$swap[1] = $r
					break
				}
				$r++
			}
			if($null -ne $swap[1]) {
				$i = $swap[0]
				$j = $swap[1]
				$temp = $Matrix[$i]
				$Matrix[$i] = $Matrix[$j]
				$Matrix[$j] = $temp
			}
			else {
				while($col -lt $Matrix[0].Count - 1) {
					$col++
					if($Matrix[$row][$col] -ne 0) { break }
				}
			}

		}
		if($col -lt $Matrix[0].Count - 1 -and $Matrix[$row][$col] -ne 0) {
			$pivots[$row] = $col
		}
		# Remove rows below pivot column.
		for($nextRow = $row + 1; $nextRow -lt $Matrix.Count; $nextRow++) {
			if($Matrix[$nextRow][$col] -ne 0) {
				$Matrix[$nextRow] = Remove-FromPivotColumn $Matrix $row $nextRow $col
			}
		}
		$col = [System.Math]::Clamp($col + 1, 0, $Matrix[0].Count - 1)
	}

	# Remove rows above the pivot column.
	$k = $Matrix.Count - 1
	while($k -ge 0 -and -not $pivots.ContainsKey($k)) {
		$k--
	}
	for($row = $k; $row -ge 1; $row--) {
		$pivotCol = $pivots[$row]
		if($null -eq $pivotCol) { continue }
		for($otherRow = $row - 1; $otherRow -ge 0; $otherRow--) {
			if($Matrix[$otherRow][$pivotCol] -ne 0) {
				$Matrix[$otherRow] = Remove-FromPivotColumn $Matrix $row $otherRow $pivotCol
			}
		}
	}

	$Matrix = Try-SetPivotsToOne $Matrix $pivots
	[pscustomobject]@{
		Pivots = $pivots
		Matrix = $Matrix
	}
}

function Remove-FromPivotColumn {
	param([bigint[][]]$Matrix, $PivotRow, $EntryRow, $Col)

	$pivotScale = [bigint]$Matrix[$PivotRow][$Col]
	$entryScale = [bigint]$Matrix[$EntryRow][$Col]
	$pivotCols = @($Matrix[$PivotRow] | ForEach-Object { $_ * $entryScale })
	$entryCols = @($Matrix[$EntryRow] | ForEach-Object { $_ * $pivotScale })
	for($i = 0; $i -lt $pivotCols.Count; $i++) {
		$entryCols[$i] = [bigint]::Subtract($entryCols[$i], $pivotCols[$i])
	}
	
	$entryCols
}

function Try-SetPivotsToOne {
	param([bigint[][]]$Matrix, $Pivots)
	
	foreach($row in $Pivots.Keys) {
		$pCol = $Pivots[$row]
		$pVal = $Matrix[$row][$pCol]
		$gcd = 1
		while($Matrix[$row][$pCol] -ne 1) {
			# Find number of variables including pivot and constant.
			$xVars = @(0..($Matrix[$row].Count - 1) | Where-Object { $Matrix[$row][$_] -ne 0 })
			$numXVars = $xVars.Count
			# Find the GCD
			$k = $xVars[0]
			$a = [bigint]::Abs($Matrix[$row][$k])
			$b = [bigint]::Abs([long]$Matrix[$row][$k+1])
			$gcd = Get-GCD $a $b
			for($i = 2; $i -lt $numXVars - 1; $i++) {
				$x = $xVars[$i]
				$b = $Matrix[$row][$x]
				
				$gcd = Get-GCD $gcd $b
			}
			# Divide each number by the GCD.
			$adjusted = @($Matrix[$row] | ForEach-Object {
				[bigint]::Divide($_, $gcd)
			})
			$Matrix[$row] = $adjusted
			if($gcd -eq 1) { break }
		}
	}
	$Matrix
}

function Create-Equations {
	param([bigint[][]]$Matrix, $Pivots)

	foreach($row in $Pivots.Keys) {
		$pivotCol = $Pivots[$row]
		$pivotVal = $Matrix[$row][$pivotCol]
		$constant = $Matrix[$row][-1]
		$eq = [pscustomobject]@{
			XVar = [int]$Pivots[$row]
			Constant = $Matrix[$row][-1]
			FreeVars = [System.Collections.Generic.Dictionary[int,bigint]]::new()
		}
		for($i = $eq.XVar + 1; $i -lt $Matrix[$row].Count - 1; $i++) {
			if($Matrix[$row][$i] -ne 0) {
				$eq.FreeVars[$i] = [bigint]::Divide(-$Matrix[$row][$i], $pivotVal)
			}
		}
		$eq
	}
}

function Test-Combinations {
	param(
		[long]$VarIndex,
		[hashtable]$CurrentValues,
		[array]$FreeVars,
		$Equations,
		[hashtable]$Bounds
	)

	# Base case
	if($VarIndex -ge $FreeVars.Count) {
		$allVars = @{}
		$valid = $true

		# Add each equation var
		foreach($eq in $Equations) {
			$val = $eq.Constant
			foreach($fv in $eq.FreeVars.Keys) {
				$val += [bigint]::Multiply($eq.FreeVars[$fv], $CurrentValues[$fv])
			}
			if($val -lt 0) {
				$valid = $false
				break
			}
			$allVars[$eq.XVar] = $val
		}
		if($valid) {
			# Add free vars
			foreach($fv in $FreeVars) {
				$allVars[$fv] = $CurrentValues[$fv]
			}
			# Add total of all vars
			$total = [long]0
			foreach($key in $allVars.Keys) {
				$total += $allVars[$key]
			}
			if($total -lt $script:optimalPresses) {
				$script:optimalPresses = $total
				$script:optimalVars = $allVars
			}
		}
		return
	}

	$fv = $FreeVars[$VarIndex]
	for($i = $Bounds[$fv].Min; $i -le $Bounds[$fv].Max; $i++) {
		$CurrentValues[$fv] = $i
		Test-Combinations ($VarIndex + 1) $CurrentValues $FreeVars $Equations $Bounds
	}
}

function Solve-System {
	param([bigint[][]]$Matrix, [switch]$Display)

	if($Display) {
		Write-Host 'Original Matrix'
		Display-Matrix $Matrix
	}

	$transform = TransformTo-ReducedRowEchelonForm $Matrix
	$pivots = $transform.Pivots
	$rref = $transform.Matrix

	if($Display) { Write-Host 'Reduced Row Echelon Form'; Display-Matrix $rref }

	$freeVars = @(0..($rref[0].Count - 2) | ForEach-Object {
		if($_ -notin $pivots.Values) { $_ }
	})

	$equations = Create-Equations $rref $pivots
	if($Display) { Display-Equations $equations }
	$bounds = @{}
	$freeVars | ForEach-Object {
		$bounds[$_] = [pscustomobject]@{Min=0;Max=13}
	}
	#Tighten bounds by single free var equations.
	foreach($eq in $equations) {
		$keys = @($eq.FreeVars.Keys)
		if($keys.Count -eq 1) {
			$fv = [int]$keys[0]
			$coeff = [long]($eq.FreeVars[$fv])
			$constant = [long]($eq.Constant)

			# constant + coeff * fv >= 0
			if($coeff -gt 0) {
				$min = [Math]::Ceiling(-$constant / $coeff)
				$bounds[$fv].Min = [Math]::Max($bounds[$fv].Min, $min)
			} else {
				$max = [Math]::Floor(-$constant / $coeff)
				$bounds[$fv].Max = [Math]::Min($bounds[$fv].Max, $max)
			}
		}
	}

	$script:optimalPresses = [long]::MaxValue
	$script:optimalVars = @{}

	# Go through bounds and test equation to find the lowest value.

	Test-Combinations 0 @{} $freeVars $equations $bounds
	
	if($script:optimalPresses -eq [long]::MaxValue) {
		Write-Host "No solutions found."
		0
		return
	}

	Write-Host "Optimal # of Presses: $($script:optimalPresses)"
	foreach($var in $script:optimalVars.Keys) {
		$x = $script:optimalVars[$var]
		Write-Host "  X$var = $x" -NoNewline
	}
	Write-Host ''
	Write-Host '-----------------------------------------'
	$script:optimalPresses
}

#---------------------Script------------------------
if($null -eq $InputFile -or $InputFile -eq '') {
	Write-Host "Needs an input file."
	return
}
. .\gcd.ps1
$machines = Get-Content $InputFile | ForEach-Object {
	$s = ([regex]::Match($_, '\[([^\]]+)\]')).Groups[1].Value
	$Indicators = $s.ToCharArray() | ForEach-Object {
		if($_ -eq '#') { [byte]1 }
		else { [byte]0 }
	}
	$Buttons = [regex]::Matches($_, '\(([^)]+)\)') | ForEach-Object {
		, [int[]]($_.Groups[1].Value -split ',')
	}
	$Joltages = [int[]](([regex]::Match($_, '\{([^}]+)\}')).Groups[1].Value -split ',')
	[pscustomobject]@{Indicators=$Indicators;Buttons=$Buttons;Joltages=$Joltages}
}
$matrices = $machines | ForEach-Object {
	[pscustomobject]@{
		Matrix = Build-Matrix -Machine $_
		Machine = $_
	}
}
if($Test) {
	$matrices
} else {
	$totalSum = 0
	$i = 1
	$matrices | ForEach-Object {
		"Matrix# $i"
		$totalSum += Solve-System -Matrix $_.Matrix -Display:$Display
		$i++
		'***********************************'
	}
	"Total Sum: $totalSum"
}
