param($InputFile)

$STEP_COST = 1
$TURN_COST = 1000
$START_CHAR = 'S'
$END_CHAR = 'E'

function Find-ShortestPath {
	param($matrix, $startPos, $endPos)

	# f(n) = g(n) + h(n) where g(n) is a node cost function and h(n) is a heuristic function.
	$openList = [System.Collections.Generic.PriorityQueue[string,int]]::new()

	$startKey = "$startPos >"
	$gScore = @{$startKey=0}
	$openList.Enqueue($startKey, 0)

	while($openList.Count -gt 0) {
		$current = $openList.Dequeue()
		$current = $current -split ' '


		$x = [int]$current[0]
		$y = [int]$current[1]

		if($matrix[$y][$x] -eq $END_CHAR) { Write-Host "FOUND"; break }

		$neighbors = @(0,-1,'^'), @(1,0,'>'), @(0,1,'v'), @(-1,0,'<') | ForEach-Object {
			,@( ($x + $_[0]), ($y + $_[1]), $_[2] )
		}
		foreach($neighbor in $neighbors) {
			$dx = [int]$neighbor[0]
			$dy = [int]$neighbor[1]
			$dir = $neighbor[2]

			if($matrix[$dy][$dx] -eq '#') { continue }

			$newCost = $gScore["$current"] + (Get-CostToNext $matrix $current[2] $dir)

			if(-not $gScore.ContainsKey("$neighbor") -or $newCost -lt $gScore["$neighbor"]) {
				$gScore["$neighbor"] = $newCost
				$fScore = $newCost + (Get-EstimateCost ($dx, $dy) $endPos)
				$openList.Enqueue("$neighbor", $fScore)
			}
		}
	}
	$gScore
}

function Find-ShortestPath2 {
	param($matrix, $startPos, $endPos)

	# f(n) = g(n) + h(n) where g(n) is a node cost function and h(n) is a heuristic function.
	$openList = [System.Collections.Generic.PriorityQueue[string,int]]::new()
	$parent = @{"$startPos"=[System.Collections.Generic.HashSet[string]]::new()}
	$closedList = [System.Collections.Generic.HashSet[string]]::new()

	$startKey = "$startPos >"
	$gScore = @{$startKey=0}
	$openList.Enqueue($startKey, 0)

	$bestCost = [int]::MaxValue
	while($openList.Count -gt 0) {
		$currentKey = $openList.Dequeue()
		$current = $currentKey -split ' '


		$x = [int]$current[0]
		$y = [int]$current[1]

		if($bestCost -lt $gScore[$currentKey]) { Write-Host "FOUND";break }
		if(-not $closedList.Add($currentKey)) { continue }
		if($matrix[$y][$x] -eq $END_CHAR) {
			$bestCost = $gScore[$currentKey]
			continue
		}

		$neighbors = @(0,-1,'^'), @(1,0,'>'), @(0,1,'v'), @(-1,0,'<') | ForEach-Object {
			,@( ($x + $_[0]), ($y + $_[1]), $_[2] )
		}
		foreach($neighbor in $neighbors) {
			$dx = [int]$neighbor[0]
			$dy = [int]$neighbor[1]
			$dir = $neighbor[2]

			if($matrix[$dy][$dx] -eq '#') { continue }
			$neighborKey = "$neighbor"
			$newCost = $gScore[$currentKey] + (Get-CostToNext $matrix $current[2] $dir)

			if(-not $gScore.ContainsKey($neighborKey) -or $newCost -le $gScore["$neighbor"]) {

				if($parent.ContainsKey($neighborKey)) {
					if($newCost -eq  $gScore[$neighborKey]) {
						[void]$parent[$neighborKey].Add($currentKey)
					} else {
						$parent[$neighborKey].Clear()
						[void]$parent[$neighborKey].Add($currentKey)
					}
				} else {
					$parent[$neighborKey] = [System.Collections.Generic.HashSet[string]]::new()
					[void]$parent[$neighborKey].Add($currentKey)
				}
				
				$gScore[$neighborKey] = $newCost
				$fScore = $newCost + (Get-EstimateCost ($dx, $dy) $endPos)
				$openList.Enqueue($neighborKey, $fScore)
			}
		}
	}
	$parent
}

function Get-EstimateCost {
	param($currentPos, $endPos)

	[System.Math]::Abs($endPos[0] - $currentPos[0]) + [System.Math]::Abs($endPos[1] - $currentPos[1])
}

function Get-CostToNext {
	param($matrix, $currentDirection, $nextDirection)

	$turns = switch($currentDirection) {
		'<' {
			if($nextDirection -in '^','v') { 1 }
			if($nextDirection -eq '>') { 2 }
		}
		'>' {
			if($nextDirection -in '^','v') { 1 }
			if($nextDirection -eq '<') { 2 }
		}
		'^' {
			if($nextDirection -in '<','>') { 1 }
			if($nextDirection -eq 'v') { 2 }
		}
		'v' {
			if($nextDirection -in '<','>') { 1 }
			if($nextDirection -eq '^') { 2 }
		}
		default { 0 }
	}

	($turns * $TURN_COST) + $STEP_COST
}

function Get-UniqueSpots {
	param($parent, $key, $startKey, $unique, $visited)

	# $nodes is an [array]
	$nodes = $parent[$key]
	if($null -eq $nodes -or $nodes.Count -eq 0) { return }
	foreach($node in $nodes) {
		if(-not $visited.Add($node)) { continue }
		$parts = $node.Split(' ')
		[void]$unique.Add("$($parts[0]),$($parts[1])")
		if($startKey -ne $node) {
			Get-UniqueSpots $parent $node $startKey $unique $visited
		}
	}
}

#-------------------------------------
$lines = Get-Content $InputFile
$matrix = [string[][]]::new($lines.Count, $lines[0].Length)

$endPos = $null
$startPos = $null
$i = 0
foreach($row in $lines) {
	$matrix[$i] = [string[]]($row.ToCharArray())
	for($j = 0; $j -lt $matrix[$i].Count; $j++) {
		if($matrix[$i][$j] -eq $START_CHAR) { $startPos = $j, $i }
		elseif($matrix[$i][$j] -eq $END_CHAR) { $endPos = $j, $i }
	}
	$i++
}

$part1 = Find-ShortestPath $matrix $startPos $endPos
$goalKey = $part1.Keys | Where-Object {
	$parts = $_ -split ' '
	[int]$parts[0] -eq $endPos[0] -and [int]$parts[1] -eq $endPos[1]
}

Write-Host "$($part1[$goalKey])"

$part2 = Find-ShortestPath2 $matrix $startPos $endPos
$goalKeys = $part2.Keys | Where-Object {
	$parts = $_ -split ' '
	[int]$parts[0] -eq $endPos[0] -and [int]$parts[1] -eq $endPos[1]
}

$unique = [System.Collections.Generic.HashSet[string]]::new()
$visited = [System.Collections.Generic.HashSet[string]]::new()
foreach($key in $goalKeys) {
	Get-UniqueSpots $part2 $key "$startPos >" $unique $visited
}
Write-Host "$($unique.Count + 1) unique spots."



















