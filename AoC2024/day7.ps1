param($InputFile, $Part)




function Permutate-Operators {
	param([array]$operators, $numSlots)
	
	$base = $operators.Count
	$maxPerms = [Math]::Pow($base, $numSlots)
	$combos = @()
	for($i = 0; $i -lt $maxPerms; $i++) {
		$combo = @()
		$val = $i
		for($j = 0; $j -lt $numSlots; $j++) {
			$combo += $operators[($val % $base)]
			$val = [Math]::Floor($val / $base)
		}
		$combos += ,$combo
	}
	
	$combos
}

function Find-ValidSolutions {
	param($equations, $operators)
	
	$valid = 0
	$seenOps = @{}
	foreach($eq in $equations) {
		$lhs = $eq.LHS
		$rhs = $eq.RHS
		$opKey = "$($operators.Count),$($rhs.Count - 1)"
		if($null -eq $seenOps[$opKey]) {
			Write-Host "  Needs operators! $opKey" -ForegroundColor DarkYellow
			$seenOps[$opKey] = Permutate-Operators $operators ($rhs.Count - 1)
		}
		
		Write-Host "$lhs = [$rhs] ($($seenOps[$opKey].Count) ops)"
		foreach($combo in $seenOps[$opKey]) {
			$number = [long]$rhs[0]
			for($i = 1; $i -lt $rhs.Count; $i++) {
				if($number -gt $lhs) { break }
				$val = $rhs[$i]
				switch($combo[$i - 1]) {
					'+' { $number += $val; break }
					'*' { $number *= $val; break }
					'||' {
						$number = [long]"$number$($val)"
					}
				}
			}
			if($number -eq $lhs) {
				Write-Host "  $lhs = $number ($combo)" -ForegroundColor Cyan
				$valid += $number
				break
			}
		}
	}
	
	$valid
}




#----------------------------------
$equations = @()
Get-Content $InputFile | ForEach-Object {
	$lhs, $rhs = $_ -split ': '
	$lhs = [long]$lhs
	$rhs = [long[]]($rhs -split ' ')
	
	$equations += [pscustomobject]@{
		LHS = $lhs
		RHS = $rhs
	}
}

if($Part -eq 1) { Find-ValidSolutions $equations @('+','*') }

if($Part -eq 2) { Find-ValidSolutions $equations @('+','*','||') }














