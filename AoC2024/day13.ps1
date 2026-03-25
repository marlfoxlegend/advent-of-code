param($InputFile, [switch]$Part2)

$COST_A = 3
$COST_B = 1
$PART2_MOD = 10000000000000

function ConvertTo-Matrices {
	param($machine)
	$A = [long[][]]::new(2,2)
	$b1 = [long[][]]::new(2,2)
	$b2 = [long[][]]::new(2,2)
	$x = @($machine.P[0], $machine.P[1])
	
	# | ax  bx |
	# | ay  by |
	$A[0][0] = $machine.A[0]
	$A[1][0] = $machine.A[1]
	$A[0][1] = $machine.B[0]
	$A[1][1] = $machine.B[1]
	
	$b1[0][0] = $x[0]
	$b1[1][0] = $x[1]
	$b1[0][1] = $A[0][1]
	$b1[1][1] = $A[1][1]
	
	$b2[0][1] = $x[0]
	$b2[1][1] = $x[1]
	$b2[0][0] = $A[0][0]
	$b2[1][0] = $A[1][0]
	
	@{A=$A;x=$x;b1=$b1;b2=$b2}
}

function Get-Determinant {
	param($2x2)
	
	($2x2[0][0] * $2x2[1][1]) - ($2x2[0][1] * $2x2[1][0])
}

function Display-Matrix {
	param($matrix)
	
	Write-Host '['
	for($i = 0; $i -lt $matrix.Count; $i++) {
		$row = @()
		for($j = 0; $j -lt $matrix[0].Count; $j++) {
			$row += $matrix[$i][$j]
		}
		Write-Host " [ $row ]"
	}
	Write-Host ']'
}

#-----------------------------------
$machines = @{}
$group = 0
$k = 0
$machines[$group] = [pscustomobject]@{A=$null;B=$null;P=$null}
foreach($line in (Get-Content $InputFile)) {
	if($line -eq '') {
		$group++
		$machines[$group] = [pscustomobject]@{A=$null;B=$null;P=$null}
		continue
	}
	$xyMatch = [regex]::Matches($line, '\d{1,}')
	if($xyMatch.Count -ne 2) { Write-Host "Malformed line: $line; Using '\d{{1,}}'"; return }
	$x = [long]$xyMatch[0].Value
	$y = [long]$xyMatch[1].Value
	switch($k) {
		0 { $machines[$group].A = $x, $y; break }
		1 { $machines[$group].B = $x, $y; break }
		2 {
			$x = $Part2 ? $x + $PART2_MOD : $x
			$y = $Part2 ? $y + $PART2_MOD : $y
			$machines[$group].P = $x, $y
			break
		}
	}
	$k = ($k + 1) % 3
}

$tokens = 0
foreach($key in @($machines.Keys)) {
	$machine = $machines[$key]
	$matrices = ConvertTo-Matrices $machine
	
	$pressesA = (Get-Determinant $matrices.b1) / (Get-Determinant $matrices.A)
	$pressesB = (Get-Determinant $matrices.b2) / (Get-Determinant $matrices.A)
	if([decimal]::IsInteger($pressesA) -and [decimal]::IsInteger($pressesB)) {
		$tokens += ($pressesA * $COST_A) + ($pressesB * $COST_B)
	}
}
$tokens












