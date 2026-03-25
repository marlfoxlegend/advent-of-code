param($InputFile, $Part)


function Subtract-Vectors {
	param([int[]]$vec1, [int[]]$vec2)

	$dx = $vec2[0] - $vec1[0]
	$dy = $vec2[1] - $vec1[1]
	
	@($dx, $dy)
}

function Add-Vectors {
	param([int[]]$vec1, [int[]]$vec2)

	$dx = $vec2[0] + $vec1[0]
	$dy = $vec2[1] + $vec1[1]
	
	@($dx, $dy)
}

function Get-AllAntennaDistances {
	param([int[][]]$points)
	$distances = @()
	for($i = 0; $i -lt $points.Count - 1; $i++) {
		for($j = $i + 1; $j -lt $points.Count; $j++) {
			$pointA = $points[$i]
			$pointB = $points[$j]
			if($pointA.Count -ne 2 -or $pointB.Count -ne 2) {
				Write-Host "($pointA) ($pointB)" -ForegroundColor Red
				continue
			}
			$distance = Subtract-Vectors $pointA $pointB
			$distances += @{Distance=$distance; Points=$pointA,$pointB}
		}
	}

	$distances
}

function Get-ValidAntiNodes {
	param($distances, $rowSize, $colSize, [switch]$getAll)

	function Verify-InBounds {
		param([int[]]$node, $rowSize, $colSize)

		$node[0] -ge 0 -and
		$node[0] -lt $colSize -and
		$node[1] -ge 0 -and
		$node[1] -lt $rowSize
	}

	#$antinodes = @()
	$antinodes = [System.Collections.Generic.HashSet[string]]::new()
	foreach($dist in $distances) {
		$pointA = $dist.Points[0]
		$pointB = $dist.Points[1]
		$distance = $dist.Distance
		Write-Host "A: ($pointA) B: ($pointB) d: ($distance)"
		$newA = Subtract-Vectors $distance $pointA
		$newB = Add-Vectors $distance $pointB
		if(Verify-InBounds $newA $rowSize $colSize) {
			#$antinodes += "$newA"
			[void]$antinodes.Add("$newA")
		}
		if(Verify-InBounds $newB $rowSize $colSize) {
			#$antinodes += "$newB"
			[void]$antinodes.Add("$newB")
		}
		if($getAll) {
			[void]$antinodes.Add("$pointA")
			[void]$antinodes.Add("$pointB")
			
			$point = $pointA.Clone()
			Write-Host "  Starting at ($point)..." -ForegroundColor Cyan
			while($true) {
				$point = Subtract-Vectors $distance $point
				if(-not (Verify-InBounds $point $rowSize $colSize)) { break }
				[void]$antinodes.Add("$point")
			}
			$point = $pointB.Clone()
			Write-Host "  ...working away from ($point)" -ForegroundColor Yellow
			while($true) {
				$point = Add-Vectors $distance $point
				if(-not (Verify-InBounds $point $rowSize $colSize)) { break }
				[void]$antinodes.Add("$point")
			}
		}
	}
	
	$antinodes
}

#--------------------------
$points = [hashtable]::new([System.StringComparer]::Ordinal)

$lines = Get-Content $InputFile
for($y = 0; $y -lt $lines.Count; $y++) {
	for($x = 0; $x -lt $lines[0].Length; $x++) {
		$xy = @($x, $y)
		$ch = $lines[$y][$x].ToString()
		if($ch -eq '.') { continue }
		if($null -eq $points[$ch]) {
			$points[$ch] = @()
		}
		$points[$ch] += ,$xy
	}
}

#$antinodes = @()
$antinodes = [System.Collections.Generic.HashSet[string]]::new()
foreach($key in $points.Keys) {
	$distances = Get-AllAntennaDistances $points[$key]
	$nodes = Get-ValidAntiNodes $distances $lines.Count $lines[0].Length -getAll:($Part -eq 2)
	[void]$antinodes.UnionWith([string[]]$nodes)
}

Write-Host "Valid antinodes: $($antinodes.Count)"














