param([string]$InputFile, $StartMaxBound = 300, $MaxOptimalFoundCount = 4, $MaxIterations = 500000, [switch]$Display, [switch]$Test)

class Rational {
    [long]$Numerator
    [long]$Denominator
    
    Rational([long]$num, [long]$den) {
		if($den -eq 0) { throw "Denominator can not be 0" }
        $gcd = [Rational]::GCD($num, $den)
        $this.Numerator = $num / $gcd
        $this.Denominator = $den / $gcd
		
		if(($this.Numerator -lt 0 -and $this.Denominator -lt 0) -or $this.Denominator -lt 0) {
			$this.Numerator = -1 * $this.Numerator
			$this.Denominator = -1 * $this.Denominator
		}
    }
    
    Rational([long]$num) {
		$den = 1
        $gcd = [Rational]::GCD($num, $den)
        $this.Numerator = $num / $gcd
        $this.Denominator = $den / $gcd
    }

    static [long] GCD([long]$a, [long]$b) {
        $a = [Math]::Abs($a)
        $b = [Math]::Abs($b)
        while ($b -ne 0) {
            $temp = $b
            $b = $a % $b
            $a = $temp
        }
        return $a
    }
	
	static [Rational] Zero() {
		return [Rational]::new(0,1)
	}
	
    [Rational] Subtract([Rational]$other) {
        $num = $this.Numerator * $other.Denominator - $other.Numerator * $this.Denominator
        $den = $this.Denominator * $other.Denominator
        return [Rational]::new($num, $den)
    }
	
	[void] Subtract2([Rational]$other) {
		$this.Numerator = $this.Numerator * $other.Denominator - $other.Numerator * $this.Denominator
		$this.Denominator = $this.Denominator * $other.Denominator
	}
	
	[Rational] Add([Rational]$other) {
        $num = $this.Numerator * $other.Denominator + $other.Numerator * $this.Denominator
        $den = $this.Denominator * $other.Denominator
        return [Rational]::new($num, $den)
    }
	
	[void] Add2([Rational]$other) {
		$this.Numerator = $this.Numerator * $other.Denominator + $other.Numerator * $this.Denominator
		$this.Denominator = $this.Denominator * $other.Denominator
	}
	
    [Rational] Multiply([Rational]$other) {
        return [Rational]::new($this.Numerator * $other.Numerator, 
                               $this.Denominator * $other.Denominator)
    }
    
    [Rational] Divide([Rational]$other) {
        return [Rational]::new($this.Numerator * $other.Denominator, 
                               $this.Denominator * $other.Numerator)
    }
	
    [bool] IsInteger() {
		return $this.Denominator -eq 1 -or [double]::IsInteger($this.ToDouble())
	}
	
	[string] ToString() {
        if ($this.Denominator -eq 1) { return $this.Numerator.ToString() }
        return "$($this.Numerator)/$($this.Denominator)"
    }
    
    [double] ToDouble() {
        return [double]$this.Numerator / [double]$this.Denominator
    }
	
    [long] ToLong() {
        return [long]$this.Numerator / [long]$this.Denominator
    }
	
	[bool] EqualTo([Rational]$other) {
		return $this.Numerator * $other.Denominator -eq $other.Numerator * $this.Denominator
	}
}

function Build-Matrix {
	param([psobject]$Machine)

	$Matrix = [Rational[][]]::new($Machine.Joltages.Count, $Machine.Buttons.Count + 1)
	for($i = 0; $i -lt $Matrix.Count; $i++) {
		for($j = 0; $j -lt $Matrix[$i].Count; $j++) {
			$Matrix[$i][$j] = [Rational]::Zero()
		}
	}
	# Go by column to so we can just iterate over the buttons.
	$ButtonIndex = 0
	foreach($Button in $Machine.Buttons) {
		foreach($Light in $Button) {
			$Matrix[$Light][$ButtonIndex] = [Rational]::new(1,1)
		}
		$ButtonIndex++
	}
	for($i = 0; $i -lt $Machine.Joltages.Count; $i++) {
		$Matrix[$i][-1] = [Rational]::new($Machine.Joltages[$i],1)
	}
	
	$Matrix
}

function Display-Matrix {
	param([Rational[][]]$Matrix)
	Write-Host '['
	for($i = 0; $i -lt $Matrix.Count; $i++) {
		$ColCount = $Matrix[0].Count - 2
		$varCols = $Matrix[$i][0..$ColCount] | ForEach-Object {
			$_.ToString()
		}
		$strVarCols = $varCols -join ', '
		$strVarCols += ' | ' + $Matrix[$i][-1].ToString()
		$row = ' [ ' + $strVarCols + ' ]'
		Write-Host $row
	}
	Write-Host ']'
}

function Create-Equations {
	param([Rational[][]]$Matrix, $Pivots)

	foreach($row in $Pivots.Keys) {
		$pivotCol = $Pivots[$row]
		$pivotVal = $Matrix[$row][$pivotCol]
		$eq = [pscustomobject]@{
			XVar = [int]$pivotCol
			Constant = $Matrix[$row][-1]
			FreeVars = [System.Collections.Generic.Dictionary[int,Rational]]::new()
		}
		for($i = $eq.XVar + 1; $i -lt $Matrix[$row].Count - 1; $i++) {
			if($Matrix[$row][$i].Numerator -ne 0) {
				$num = -$Matrix[$row][$i].Numerator
				$den = $Matrix[$row][$i].Denominator
				$eq.FreeVars[$i] = [Rational]::new($num,$den)
			}
		}
		$eq
	}
}

function Display-Equations {
	param($Equations)

	foreach($eq in $Equations) {
		# Rational
		$constant = $eq.Constant
		$xvar = $eq.xvar
		$strEq = "X$xvar = $constant"
		foreach($fv in $eq.FreeVars.Keys) {
			# Rational coeff
			$coeff = $eq.FreeVars[$fv]
			$op = $coeff.Numerator -lt 0 ? ' - ' : ' + '
			$strEq += $op
			if($coeff.ToDouble() -eq 1 -or $coeff.ToDouble() -eq -1) {
				$strEq += "X$fv"
			} else {
				$cf = [Math]::Abs($coeff.Numerator)
				$strEq += "${cf}*X$fv"
			}
		}
		Write-Host $strEq
	}
}

function Solve-Equations {
	param($Equations, $Values)
	
	$sum = [Rational]::Zero()
	foreach($eq in $Equations) {
		# Rational constant, runningSum, coeff, val, sum
		$constant = $eq.Constant
		$runningSum = $constant
		$xvar = $eq.XVar
		$filledin = ''
		$simplified = ''
		foreach($fv in $eq.FreeVars.Keys) {
			$coeff = $eq.FreeVars[$fv]
			$val = $Values[$fv]
			$filledin += " + ($coeff * $val)"
			$runningSum = $runningSum.Add($coeff.Multiply($val))
			$simplified += " + ($runningSum)"
		}
		$sum = $sum.Add($runningSum)
		$filledin = "X$xvar = $constant" + $filledin
		$simplified = " $xvar = $runningSum" + $simplified
		Write-Host $filledin
		Write-Host $simplified
	}
	Write-Host "Total: $sum"
}

function TransformTo-ReducedRowEchelonForm {
	param([Rational[][]]$Matrix)

	$col = 0
	# $pivots[row] = col
	$pivots = [System.Collections.Generic.Dictionary[int,int]]::new()
	for($row = 0; $row -lt $Matrix.Count; $row++) {
		# First swap with rows containing a nonzero.
		$swap = @($row, $null)
		while($Matrix[$row][$col].Numerator -eq 0 -and $col -lt $Matrix[$row].Count - 1) {
			# Find row with a 1 in $col.
			$r = $row + 1
			while($r -lt $Matrix.Count) {
				if($Matrix[$r][$col].Numerator -ne 0) {
					$swap[1] = $r
					break
				}
				$r++
			}
			if($null -ne $swap[1]) {
				# Found a row with non-zero.
				$i = $swap[0]
				$j = $swap[1]
				$temp = $Matrix[$i]
				$Matrix[$i] = $Matrix[$j]
				$Matrix[$j] = $temp
			}
			else {
				# Found all zeroes in the column.
				# Move over 1 column and try again.
				$col++
			}
		}

		if(($col -lt $Matrix[0].Count - 1) -and $Matrix[$row][$col].Numerator -ne 0) {
			$pivots[$row] = $col
		}
		# Remove rows below pivot column.
		for($nextRow = $row + 1; $nextRow -lt $Matrix.Count; $nextRow++) {
			if($Matrix[$nextRow][$col].Numerator -ne 0) {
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
		if($Matrix[$row][$pivotCol].Numerator -eq 0) { continue }
		for($otherRow = $row - 1; $otherRow -ge 0; $otherRow--) {
			if($Matrix[$otherRow][$pivotCol].Numerator -ne 0) {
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
	param([Rational[][]]$Matrix, $PivotRow, $EntryRow, $Col)

	#$pivotScale = [double]$Matrix[$PivotRow][$Col]
	#$entryScale = [double]$Matrix[$EntryRow][$Col]
	$pivotCols = $Matrix[$PivotRow]
	$entryCols = $Matrix[$EntryRow]
	$scale = $entryCols[$Col].Divide($pivotCols[$Col])
	
	$newRow = @()
	for($i = 0; $i -lt $pivotCols.Count; $i++) {
		$scaledPivot = $pivotCols[$i].Multiply($scale)
		$entryCols[$i].Subtract2($scaledPivot)
		$newRow += $entryCols[$i]
	}
	$newRow
}

function Try-SetPivotsToOne {
	param([Rational[][]]$Matrix, $Pivots)
	
	foreach($row in $Pivots.Keys) {
		$pCol = $Pivots[$row]
		$pVal = $Matrix[$row][$pCol]
		$Matrix[$row] = @($Matrix[$row] | ForEach-Object {
			$_.Divide($pVal)
		})
	}
	$Matrix
}

function Test-Combinations {
	param(
		[long]$VarIndex,
		[hashtable]$CurrentValues,
		[array]$FreeVars,
		$Equations,
		[hashtable]$Bounds,
		[switch]$Test
	)
	if($script:optimalFoundCount -ge $script:maxOptimalFoundCount) { return }
	if($script:currentIteration -ge $script:maxIterations -and $script:optimalFoundCount -gt 0) {
		return
	}
	# Base case
	if($VarIndex -ge $FreeVars.Count) {
		$allVars = @{}
		$valid = $true

		# Add each equation var
		foreach($eq in $Equations) {
			$constant = $eq.constant
			$val = $constant
			foreach($fv in $eq.FreeVars.Keys) {
				$x = $eq.FreeVars[$fv].Multiply($CurrentValues[$fv])
				$val = $val.Add($x)
			}
			if($val.Numerator -lt 0 -or -not $val.IsInteger()) {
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
			$total = [Rational]::Zero()
			foreach($key in $allVars.Keys) {
				$total = $total.Add($allVars[$key])
			}
			if(-not $total.IsInteger()) { return }
			if($total.ToLong() -lt $script:optimalPresses) {
				$script:optimalPresses = $total.ToLong()
				$script:optimalVars = $allVars
				$script:optimalFoundCount = 1
				$script:currentIteration = 0
				Write-Host "  New low: $total (Seen: $($script:optimalFoundCount))"
			}
			elseif($total -eq $script:optimalPresses) {
				$script:optimalFoundCount++
				Write-Host "                   (Seen: $($script:optimalFoundCount))"
			}
		}
		$script:currentIteration++
		return
	}

	$fv = $FreeVars[$VarIndex]

	for($i = $Bounds[$fv].Min; $i -le $Bounds[$fv].Max; $i++) {
		$CurrentValues[$fv] = [Rational]::new($i)
		Test-Combinations ($VarIndex + 1) $CurrentValues $FreeVars $Equations $Bounds -Test:$Test
	}
}

function Tighten-Bounds {
	param($Equations, $Bounds)
	
	#Tighten bounds by single free var equations.
	$singleVars = @()
	foreach($eq in $Equations) {
		$keys = @($eq.FreeVars.Keys)
		if($keys.Count -eq 1) {
			$fv = $keys[0]
			$coeff = $eq.FreeVars[$fv]
			$constant = [Rational]::new(-$eq.Constant.Numerator, $eq.Constant.Denominator)
			$singleVars += $fv
			# coeff * fv >= -constant --> negative coeff switches sign
			if($coeff.Numerator -gt 0) {
				$min = [Math]::Ceiling($constant.Divide($coeff).ToDouble())
				$bounds[$fv].Min = [Math]::Max($bounds[$fv].Min, $min)
			} else {
				$max = [Math]::Floor($constant.Divide($coeff).ToDouble())
				$bounds[$fv].Max = [Math]::Min($bounds[$fv].Max, $max)
			}
			Write-Host "Bounds: X$fv [$($bounds[$fv].Min), $($bounds[$fv].Max)]"
		}
	}
}

function Solve-System {
	param([Rational[][]]$Matrix, [switch]$Display, [switch]$Test)

	if($Display) { Write-Host 'Original Matrix'; Display-Matrix $Matrix }

	$transform = TransformTo-ReducedRowEchelonForm $Matrix
	$pivots = $transform.Pivots
	$rref = $transform.Matrix
	
	if($Display) { Write-Host 'Reduced Row Echelon Form'; Display-Matrix $rref }

	$freeVars = @(0..($rref[0].Count - 2) | ForEach-Object {
		if($_ -notin $pivots.Values) { $_ }
	})

	$Equations = Create-Equations $rref $pivots
	if($Display) { Display-Equations $Equations }
	$bounds = @{}
	$freeVars | ForEach-Object {
		$bounds[$_] = [pscustomobject]@{Min=0;Max=$StartMaxBound}
	}

	$script:optimalPresses = [long]::MaxValue
	$script:optimalVars = @{}
	$script:optimalFoundCount = 0
	$script:maxOptimalFoundCount = $MaxOptimalFoundCount
	$script:maxIterations = $MaxIterations
	$script:currentIteration = 0
	
	# No Free Vars solve by adding each Constant
	if($freeVars.Count -eq 0) {
		$sum = [Rational]::Zero()
		foreach($eq in $Equations) {
			$script:optimalVars[$eq.XVar] = $eq.Constant
			$sum = $sum.Add($eq.Constant)
		}
		$script:optimalPresses = $sum.ToLong()
	} else {		
		Tighten-Bounds $Equations $bounds
		# Go through bounds and test equation to find the lowest value.
		Test-Combinations 0 @{} $freeVars $Equations $bounds -Test:$Test
	}
	
	if($script:optimalPresses -eq [long]::MaxValue) {
		Write-Host "No solutions found."
		0
		return
	}
	Write-Host "Optimal # of Presses: $($script:optimalPresses)"
	foreach($var in ($script:optimalVars.Keys | Sort-Object)) {
		$x = $script:optimalVars[$var]
		Write-Host "  X$var = $x" -NoNewline
	}
	Write-Host ''
	Write-Host ''
	$script:optimalPresses
}

#---------------------------------------------------

if($null -eq $InputFile -or $InputFile -eq '') {
	Write-Host "Needs an input file."
	return
}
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

if(-not $Test) {
	$totalSum = 0
	$i = 0
	$badSolutions = @()
	$matrices | ForEach-Object {
		Write-Host "Matrix# $i"
		$sum = Solve-System -Matrix $_.Matrix -Display:$Display
		if($sum -eq 0) {
			$badSolutions += $i
		}
		$totalSum += $sum
		$i++
		Write-Host '***********************************'
	}
	Write-Host "Total Sum: $totalSum"
	if($badSolutions.Count -gt 0) {
		$i = 0
		while($i -lt $badSolutions.Count) {
			Write-Host "Bad Matrix #$($badSolutions[$i])"
			$j = $badSolutions[$i]
			Display-Matrix $matrices[$j].Matrix
			$rref = TransformTo-ReducedRowEchelonForm $matrices[$j].Matrix
			Display-Matrix $rref.Matrix
			$eqs = Create-Equations $rref.Matrix $rref.Pivots
			Display-Equations $eqs
			$i++
		}
	}
}
