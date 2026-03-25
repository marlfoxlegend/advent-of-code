param($InputFile, [int]$Part)

function Get-DirectionName {
	param([int]$direction)

	switch($direction) {
		0 { 'N'; break }
		1 { 'E'; break }
		2 { 'S'; break }
		3 { 'W'; break }
	}
}

function Walk-Route {
	param([int[][]]$matrix, $startPos)

	$reachedEdge = $false
	$row = $startPos[0]
	$col = $startPos[1]
	$direction = 0		# 0-north 1-east 2-south 3-west
	$distinct = 1
	$obstructions = @{}
	$looped = $false
	while(-not $reachedEdge) {
		switch ($direction) {
			0 { $row--; break }
			1 { $col++; break }
			2 { $row++; break }
			3 { $col--; break }
		}

		$exitRight = $col -ge $matrix[0].Count -and $direction -eq 1
		$exitLeft = $col -lt 0 -and $direction -eq 3
		$exitBottom = $row -ge $matrix.Count -and $direction -eq 2
		$exitTop = $row -lt 0 -and $direction -eq 0
		if($exitRight -or $exitLeft -or $exitBottom -or $exitTop) { $reachedEdge = $true; break }

		if($matrix[$row][$col] -eq -1) {
			$rowCol = "$row,$col"
			$key = "$rowCol,$direction"
			if($obstructions[$key]) {
				$looped = $true
				break
			} else {
				$obstructions[$key] = $true
			}
			switch($direction) {
				0 { $row++; break }
				1 { $col--; break }
				2 { $row--; break }
				3 { $col++; break }
			}
			$direction = ($direction + 1) % 4
			
		}
		elseif($matrix[$row][$col] -eq 0) {
			$matrix[$row][$col] = 1
			$distinct++
		}
	}

	@{
		Distinct = $distinct
		Matrix = $matrix
		Looped = $looped
	}
}

function Do-Part1 {
	param([int[][]]$matrix, $startPos)


	Walk-Route $matrix $startPos
}

function Do-Part2 {
	param([int[][]]$matrix, $startPos)

	$original = (Walk-Route $matrix $startPos).Matrix
	$blocksPassed = @{}
	for($i = 0; $i -lt $original.Count; $i++) {
		for($j = 0; $j -lt $original[0].Count; $j++) {
			if($original[$i][$j] -eq 1 -and ($i -ne $startPos[0] -or $j -ne $startPos[1])) {
				$blocksPassed["$i,$j"] = ($i,$j)
			}
		}
	}

	$numLooped = 0
	$counter = 1
	$maxValues = $blocksPassed.Values.Count
	foreach($blockPassed in $blocksPassed.Values) {
		if(($counter % 100) -eq 0 -or $counter -eq 1) {
			Write-Host "($counter/$maxValues)..." -ForegroundColor DarkYellow
		}
		$counter++
		$row, $col = $blockPassed
		$temp = $matrix[$row][$col]
		$matrix[$row][$col] = -1
		$looped = (Walk-Route $matrix $startPos).Looped
		if($looped) { $numLooped++ }
		$matrix[$row][$col] = $temp
	}
	
	$numLooped
}

#------------------------
$lines = Get-Content $InputFile
$matrix = [int[][]]::new($lines.Count, $lines[0].Length)
$startPos = $null
for($i = 0; $i -lt $lines.Count; $i++) {
	for($j = 0; $j -lt $lines[0].Length; $j++) {
		switch($lines[$i][$j]) {
			'#' { $matrix[$i][$j] = -1; break }
			'^' {
					$startPos = @($i, $j)
					$matrix[$i][$j] = 1
					break
				}
		}
	}
}

if($Part -eq 1) {
	$answer1 = Do-Part1 $matrix $startPos
	$distinct = $answer1.Distinct

	Write-Host "$distinct distinct visits."
	return
}
if($Part -eq 2) {
	$answer2 = Do-Part2 $matrix $startPos
	Write-Host "Obstruction loop spots: $answer2"
	return
}










