param($InputFile, $Part)

$MAX_DIFFICULTY = 9

function Count-Paths {
	param([int[][]]$matrix, [int[]]$trailhead, $seenPaths)

	function Follow-Path {
		param([int[][]]$matrix, [int[]]$step, [int[]]$direction, $difficulty)

		if($difficulty -eq $MAX_DIFFICULTY) {
			@{
				Part1 = "$($step[0]),$($step[1])"
				Part2 = 1
			}
		}

		$target = $difficulty + 1
		# Check for next valid directions
		foreach($direction in @(1,0), @(-1,0), @(0,1), @(0,-1)) {
			$row, $col = Add-Vectors $direction $step
			if(Test-OutBounds $matrix ($row, $col)) { continue }
			if($matrix[$row][$col] -eq $target) {
				Follow-Path $matrix @($row, $col) $direction $target
			}
		}
	}
	
	foreach($direction in @(1,0), @(-1,0), @(0,1), @(0,-1)) {
		$row, $col = Add-Vectors $direction $trailhead
		if(Test-OutBounds $matrix ($row, $col)) { continue }
		if($matrix[$row][$col] -eq 1) {
			Follow-Path $matrix @($row, $col) $direction 1
		}
	}
}

# Test (y, x) value against bounds
function Test-OutBounds {
	param([object[][]]$matrix, [int[]]$testVal)
	
	$invalidY = ($testVal[0] -lt 0 -or $testVal[0] -ge $matrix.Count)
	$invalidX = ($testVal[1] -lt 0 -or $testVal[1] -ge $matrix[0].Count)
	
	$invalidY -or $invalidX
}
# Add (y, x) vectors.
function Add-Vectors {
	param($vec1, $vec2)

	#if($null -eq $vec1 -or $null -eq $vec2) { @(0, 0); return }
	# ( y + y), (x + x)
	$deltaY = $vec1[0] + $vec2[0]
	$deltaX = $vec1[1] + $vec2[1]
	
	@($deltaY, $deltaX)
}

#------------------------------
$lines = Get-Content $InputFile
$matrix = [int[][]]::new($lines.Count, $lines[0].Length)

for($i = 0; $i -lt $lines.Count; $i++) {
	$matrix[$i] = [int[]]([string[]]$lines[$i].ToCharArray())
}

$trailheads = 0..($matrix.Count - 1) | ForEach-Object {
	$row = $_
	0..($matrix[0].Count - 1) | ForEach-Object {
		if($matrix[$row][$_] -eq 0) {
			# Create (y,x) pairs
			,@($row, $_)
		}
	}
}

$totalPaths = 0
foreach($trailhead in $trailheads) {
	if($Part -eq 1) {
		$paths = (Count-Paths $matrix $trailhead).Part1
		$totalPaths += ($paths | Select-Object -Unique).Count
	}
	elseif($Part -eq 2) {
		$totalPaths += ((Count-Paths $matrix $trailhead).Part2 | Measure-Object -Sum).Sum
	}
}

Write-Host (
	$Part -eq 1 ? "Unique paths: $totalPaths" :
	$Part -eq 2 ? "Total paths: $totalPaths" : "No chosen part."
)











