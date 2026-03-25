param($InputFile)

function Display-Path {
	param([string[][]]$matrix, [string[]]$path)
	
	foreach($p in $path) {
		$coords = $p -split ' '
		$x = $coords[0]
		$y = $coords[1]
		$matrix[$y][$x] = 'O'
	}
	
	foreach($row in $matrix) {
		Write-Host "$row"
	}
}

function Set-Bytes {
	param([string[][]]$matrix, [int[][]]$bytes, $count)
	
	for($i = 0; $i -lt $count; $i++) {
		$x = $bytes[$i][0]
		$y = $bytes[$i][1]
		$matrix[$y][$x] = '#'
	}
}

function Find-ShortestPath {
	param($matrix, $startPos, $endPos)

	# f(n) = g(n) + h(n) where g(n) is a node cost function and h(n) is a heuristic function.
	$openList = [System.Collections.Generic.PriorityQueue[string,int]]::new()

	$startKey = "$startPos"
	$gScore = @{ $startKey = 0 }
	$openList.Enqueue($startKey, 0)
	$parent = @{ $startKey = $null }

	while($openList.Count -gt 0) {
		$current = $openList.Dequeue()
		$current = $current -split ' '
		$currentKey = "$current"

		$x = [int]$current[0]
		$y = [int]$current[1]

		if($x -eq $endPos[0] -and $y -eq $endPos[1]) { break }

		$neighbors = @(0,-1), @(1,0), @(0,1), @(-1,0) | ForEach-Object {
			$dx = $x + $_[0]
			$dy = $y + $_[1]
			if($dx -ge 0 -and $dx -lt $matrix[0].Count -and $dy -ge 0 -and $dy -lt $matrix.Count) {
				,@( ($x + $_[0]), ($y + $_[1]) )
			}
		}
		foreach($neighbor in $neighbors) {
			$dx = [int]$neighbor[0]
			$dy = [int]$neighbor[1]

			if($matrix[$dy][$dx] -eq '#') { continue }

			$newCost = $gScore[$currentKey] + 1
			
			$neighborKey = "$neighbor"
			
			#Write-Host "gScore[$currentKey] = $($gScore[$currentKey]) | gScore[$neighborKey] = $($gScore[$neighborKey])"

			if(-not $gScore.ContainsKey($neighborKey) -or $newCost -lt $gScore[$neighborKey]) {
				$gScore[$neighborKey] = $newCost
				$fScore = $newCost + (Get-EstimateCost @($dx, $dy) $endPos)
				$openList.Enqueue($neighborKey, $fScore)
				$parent[$neighborKey] = $currentKey
			}
		}
	}
	@{ Parent = $parent; Scores = $gScore }
}

function Get-EstimateCost {
	param($currentPos, $endPos)

	[System.Math]::Abs($endPos[0] - $currentPos[0]) + [System.Math]::Abs($endPos[1] - $currentPos[1])
}

function Find-PathThruBytes {
	param($matrix, $bytes, $numBytes, $maxSize)

	Set-Bytes $matrix $bytes $numBytes
	$ret = Find-ShortestPath $matrix @(0,0) @(($maxSize - 1), ($maxSize - 1))
	$parent = $ret.Parent
	$endKey = $parent.Keys | Where-Object {
		$key = $_ -split ' '
		$key[0] -eq ($maxSize - 1) -and $key[1] -eq ($maxSize - 1)
	}

	if($null -eq $endKey) { return $null }
	$node = $endKey
	$path = @()
	while($null -ne $node) {
		$path += $node
		
		$node = $parent[$node]
	}
	$path[-1..(-$path.Count)]
}

function Create-NewMatrix {
	param($maxSize)
	
	$matrix = [string[][]]::new($maxSize, $maxSize)
	for($i = 0; $i -lt $maxSize; $i++) {
		$matrix[$i] = @('.') * $maxSize
	}
	$matrix
}
#-------------------------------
$MAX_SIZE = 71

$bytes = Get-Content $InputFile | ForEach-Object {
	$x, $y = [int[]]($_ -split ',')
	,@($x, $y)
}

$matrix = Create-NewMatrix $MAX_SIZE

$path = Find-PathThruBytes $matrix $bytes 1024 $MAX_SIZE
Write-Host ($path.Count - 1)
#Display-Path $matrix $path

$low = 1025
$high = $bytes.Count
while($low -lt $high) {
	$mid = [System.Math]::Truncate(($low + $high) / 2)
	$matrix = Create-NewMatrix $MAX_SIZE
	Set-Bytes $matrix $bytes $mid
	$parent = (Find-ShortestPath $matrix @(0,0) ($MAX_SIZE - 1),($MAX_SIZE - 1)).Parent
	$end = $parent.Keys | Where-Object {
		$key = $_ -split ' '
		$key[0] -eq ($MAX_SIZE - 1) -and $key[1] -eq ($MAX_SIZE - 1)
	}
	if($null -ne $end) {
		$low = $mid + 1
	} else {
		$high = $mid
	}
}
Write-Host "$($bytes[$low - 1])"











