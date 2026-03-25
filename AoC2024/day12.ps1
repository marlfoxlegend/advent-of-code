param($InputFile, $Part)

function Fill-Regions {
	param($matrix)
	
	$visited = [System.Collections.Generic.HashSet[string]]::new()
	$regions = @{}
	$currentTarget = $null
	$regionId = 0
	for($y = 0; $y -lt $matrix.Count; $y++) {
		for($x = 0; $x -lt $matrix[0].Count; $x++) {
			if($visited.Contains("$x,$y")) { continue }
			
			$currentTarget = $matrix[$y][$x]
			$region = Fill-Region $matrix @($x,$y) $currentTarget $visited
			$regions[$regionId] = @{Region=$region;Letter=$currentTarget}
			$regionId++
		}
	}
	
	$regions
}

function Fill-Region {
	param($matrix, $seed, $target, $visited)
	
	$region = [System.Collections.Generic.List[int[]]]::new()
	$stack = [System.Collections.Generic.Stack[int[]]]::new()
	$stack.Push($seed)
	
	while($stack.Count -gt 0) {
		$x, $y = $stack.Pop()
		
		if($x -lt 0 -or $x -ge $matrix[0].Count -or $y -lt 0 -or $y -ge $matrix.Count) { continue }
		if($matrix[$y][$x] -ne $target) { continue }
		if(-not $visited.Add("$x,$y")) { continue }
		$xy = @($x, $y)
		[void]$region.Add($xy)
		
		$stack.Push(@(($x + 1), $y))
		$stack.Push(@(($x - 1), $y))
		$stack.Push(@($x, ($y + 1)))
		$stack.Push(@($x, ($y - 1)))
	}
	,$region
}

function Find-Perimeters {
	param($matrix, $regions)

	$perimeters = [System.Collections.Generic.List[pscustomobject]]::new()
	foreach($key in $regions.Keys) {
		$region = $regions[$key]
		$area = $region.Region.Count
		$letter = $region.Letter
		$perimeter = Find-Perimeter $matrix $region
		$cost = $area * $perimeter
		
		[void]$perimeters.Add([pscustomobject]@{ Area=$area;Perimeter=$perimeter;Letter=$letter;Cost=$cost })
	}
	
	$perimeters
}

function Find-Perimeter {
	param($matrix, $region)
	
	$perimeter = 0
	$target = $region.Letter
	$directions = @( @(0,-1), @(0,1), @(-1,0), @(1,0) )
	foreach($point in @($region.Region)) {
		$x, $y = $point
		foreach($direction in $directions) {
			$dx = [int]$x + $direction[0]
			$dy = [int]$y + $direction[1]
			if($dx -lt 0 -or $dx -ge $matrix[0].Count -or $dy -lt 0 -or $dy -ge $matrix.Count) {
				$perimeter++
			}
			elseif($matrix[$dy][$dx] -ne $target) {
				$perimeter++
			}
		}
	}
	
	$perimeter
}

function Find-AllSides {
	param($matrix, $regions)
	
	foreach($key in @($regions.Keys)) {
		$region = $regions[$key]
		$region['Sides'] = Find-Sides $matrix $region
	}
}

function Find-Sides {
	param($matrix, $region)
	
	$boundaries = Get-Boundaries $matrix $region
	
	$hgroups = $boundaries | Where-Object { $_.DirY -ne 0 } | Group-Object DirY, Y
	$vgroups = $boundaries | Where-Object { $_.DirX -ne 0 } | Group-Object DirX, X
	
	$sides = 0
	foreach($grp in $hgroups) {
		# Get all point-like objects.
		$points = $grp.Group | Sort-Object DirY, Y, X | Select-Object X, Y
		$sides++
		for($i = 1; $i -lt $points.Count; $i++) {
			$x1 = $points[$i - 1].X
			$y1 = $points[$i - 1].Y
			$x2 = $points[$i].X
			$y2 = $points[$i].Y
			if($y2 -ne $y1 -or $x2 -gt ($x1 + 1)) {
				$sides++
			}
		}
	}
	
	foreach($grp in $vgroups) {
		$points = $grp.Group | Sort-Object DirX, X, Y | Select-Object X, Y
		$sides++
		for($i = 1; $i -lt $points.Count; $i++) {
			$x1 = $points[$i - 1].X
			$y1 = $points[$i - 1].Y
			$x2 = $points[$i].X
			$y2 = $points[$i].Y
			if($x2 -ne $x1 -or $y2 -gt ($y1 + 1)) {
				$sides++
			}
		}
	}
	
	$sides
}

function Get-Boundaries {
	param($matrix, $region)
	$boundaries = [System.Collections.Generic.List[psobject]]::new()
	$target = $region.Letter
	$maxX = $matrix[0].Count
	$maxY = $matrix.Count
	foreach($point in @($region.Region)) {
		$x, $y = $point
		foreach($dir in @(@(0,-1), @(0,1), @(-1,0), @(1,0))) {
			$dx = $x + $dir[0]
			$dy = $y + $dir[1]
			if($dx -lt 0 -or $dx -ge $maxX -or $dy -lt 0 -or $dy -ge $maxY -or $matrix[$dy][$dx] -ne $target) {
				[void]$boundaries.Add([pscustomobject]@{ X=$x; Y=$y; DirX=$dir[0]; DirY=$dir[1] })
			}
		}
	}
	
	$boundaries
}

#-------------------------------
$lines = Get-Content $InputFile
$matrix = [string[][]]::new($lines.Count, $lines[0].Length)

for($y = 0; $y -lt $matrix.Count; $y++) {
	for($x = 0; $x -lt $matrix[0].Count; $x++) {
		$matrix[$y][$x] = [string]$lines[$y][$x]
	}
}

$regions = Fill-Regions $matrix
if($Part -eq 1) {
	$perimeters = Find-Perimeters $matrix $regions
	$total = 0
	foreach($perimeter in $perimeters) {
		$letter = $perimeter.Letter
		$area = $perimeter.Area
		$perim = $perimeter.Perimeter
		$cost = $perimeter.Cost
		$total += $cost
		Write-Host "${letter}: $area x $perim = $cost"
	}
	Write-Host ''
	Write-Host "Total: $total"
	return
}
if($Part -eq 2) {
	Find-AllSides $matrix $regions
	
	$total = 0
	foreach($key in $regions.Keys) {
		$region = $regions[$key]
		$letter = $region.Letter
		$area = $region.Region.Count
		$sides = $region.Sides
		$cost = $area * $sides
		$total += $cost
		
		Write-Host "${letter}: $area x $sides = $cost"
	}
	Write-Host ''
	Write-Host "Total: $total"
	return
}





