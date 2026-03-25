param($InputFile, $MinSavings = 100)

function Get-Distances {
	param($map, $startPos, $endPos)
	
	$queue = [System.Collections.Generic.Queue[string]]::new()
	$dist = @{}
	$startKey = "$startPos"
	
	$dist[$startKey] = 0
	$queue.Enqueue($startKey)
	
	while($queue.Count -gt 0) {
		$current = $queue.Dequeue()
		$x, $y = [int[]]($current -split ' ')
		if($x -eq $endPos[0] -and $y -eq $endPos[1]) { break }
		
		foreach($delta in @(0,-1), @(1,0), @(0,1), @(-1,0)) {
			$dx = $delta[0] + $x
			$dy = $delta[1] + $y
			$d = $dist["$x $y"]
			if($dx -lt 0 -or $dx -ge $map[0].Count -or $dy -lt 0 -or $dy -ge $map.Count) { continue }
			if($map[$dy][$dx] -eq '#') { continue }
			
			if(-not $dist.Contains("$dx $dy")) {
				$dist["$dx $dy"] = ($d + 1)
				$queue.Enqueue("$dx $dy")
			}
		}
	}
	$dist
}

function Run-Part1 {
	param($map, $startPos, $endPos, $cheatAmount)
	$dist = Get-Distances $map $startPos $endPos
	
	# Check each neighbor + $cheatAmount then compare distances
	# Savings = steps of current - steps of neighbor - $cheatAmount
	$cheats = @{}
	foreach($key in $dist.Keys) {
		$d = $dist[$key]
		
		$x, $y = [int[]]($key -split ' ')
		
		foreach($delta in @(0,-$cheatAmount), @($cheatAmount,0), @(0,$cheatAmount), @(-$cheatAmount,0)) {
			[int]$dx = $x + $delta[0]
			[int]$dy = $y + $delta[1]
			
			if($dx -lt 0 -or $dx -ge $map[0].Count -or $dy -lt 0 -or $dy -ge $map.Count) { continue }
			if($map[$dy][$dx] -eq '#') { continue }
			
			$savings = $d - $dist["$dx $dy"] - $cheatAmount
			if($savings -ge $MinSavings) {
				if($cheats.ContainsKey($savings)) {
					$cheats[$savings]++
				} else {
					$cheats[$savings] = 1
				}
			}
		}
	}
	
	($cheats.Values | Measure-Object -AllStats).Sum
}

function Run-Part2 {
	param($map, $startPos, $endPos, $cheatAmount)
	
	$dist = Get-Distances $map $startPos $endPos
	
	# Check each neighbor + $cheatAmount then compare distances
	# Savings = steps of current - steps of neighbor - $cheatAmount
	$cheats = @{}
	foreach($key in $dist.Keys) {
		$d = $dist[$key]
		
		$x, $y = [int[]]($key -split ' ')
		
		for($cy = -$cheatAmount; $cy -le $cheatAmount; $cy++) {
			for($cx = -$cheatAmount; $cx -le $cheatAmount; $cx++) {
				$dx = $x + $cx
				$dy = $y + $cy
				$manhattan = [System.Math]::Abs($x - $dx) + [System.Math]::Abs($y - $dy)
				if($manhattan -gt $cheatAmount -or $manhattan -lt 2) { continue }
				if($dx -lt 0 -or $dx -ge $map[0].Count -or $dy -lt 0 -or $dy -ge $map.Count) { continue }
				if($map[$dy][$dx] -eq '#') { continue }
				
				$savings = $d - $dist["$dx $dy"] - $manhattan
				if($savings -ge $MinSavings) {
					if($cheats.ContainsKey($savings)) {
						$cheats[$savings]++
					} else {
						$cheats[$savings] = 1
					}
				}
			}
		}
	}
	
	($cheats.Values | Measure-Object -AllStats).Sum
}

#---------------------------------------
$lines = Get-Content $InputFile
$map = [string[][]]::new($lines.Count, $lines[0].Length)

$y = 0
$startPos = $null
$endPos = $null
foreach($line in $lines) {
	$map[$y] = [string[]]($line.ToCharArray())
	if($line.Contains('S')) {
		$x = $line.IndexOf('S')
		$startPos = @($x,$y)
	}
	if($line.Contains('E')) {
		$x = $line.IndexOf('E')
		$endPos = @($x,$y)
	}
	$y++
}

#Write-Host (Run-Part1 $map $startPos $endPos 2)

Write-Host (Run-Part2 $map $startPos $endPos 20)













