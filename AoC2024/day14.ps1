param($InputFile, [switch]$Test, [switch]$Part2)

$WIDTH = $Test ? 11 : 101
$HEIGHT = $Test ? 7 : 103

function Display-Robots {
	param($robots)
	$matrix = [string[][]]::new($HEIGHT, $WIDTH)
	for($i = 0; $i -lt $HEIGHT; $i++) {
		for($j = 0; $j -lt $WIDTH; $j++) {
			$matrix[$i][$j] = '.'
		}
	}
	
	foreach($robot in $robots) {
		$x, $y = $robot.Final
		$matrix[$y][$x] = '@'
	}
	
	foreach($row in $matrix) {
		Write-Host "$row`n"
	}
}

function Move-Robots {
	param([psobject[]]$robots, [long]$numRotations)
	
	foreach($robot in $robots) {
		$velX = $robot.Velocity[0] * $numRotations
		$velY = $robot.Velocity[1] * $numRotations
		
		$x = ($robot.Start[0] + $velX) % $WIDTH
		$y = ($robot.Start[1] + $velY) % $HEIGHT
		
		if($x -lt 0) { $x += $WIDTH }
		if($y -lt 0) { $y += $HEIGHT }
		
		$robot.Final = $x,$y
	}
}

function Test-Quadrant {
	param($robots)
	
	$middleVertical =  [System.Math]::Truncate($WIDTH / 2)
	$middleHorizontal = [System.Math]::Truncate($HEIGHT / 2)
	
	$numInQuadrant = @{1=0;2=0;3=0;4=0}
	
	foreach($robot in $robots) {
		$final = $robot.Final
		if($final[0] -gt $middleVertical -and $final[1] -lt $middleHorizontal) {
			$numInQuadrant[1]++
		}
		elseif($final[0] -lt $middleVertical -and $final[1] -lt $middleHorizontal) {
			$numInQuadrant[2]++
		}
		elseif($final[0] -lt $middleVertical -and $final[1] -gt $middleHorizontal) {
			$numInQuadrant[3]++
		}
		elseif($final[0] -gt $middleVertical -and $final[1] -gt $middleHorizontal) {
			$numInQuadrant[4]++
		}
	}
	
	$numInQuadrant
}

function Find-Tree {
	param($robots)
	
	$mov = 1
	while($true) {
		Write-Host "Move $mov"
		Move-Robots $robots $mov
		$xs = $robots | ForEach-Object { $_.Final[0] }
		$ys = $robots | ForEach-Object { $_.Final[1] }
		
		$meanx = (Measure-Object $xs -Sum).Sum / $xs.Count
		$meany = (Measure-Object $ys -Sum).Sum / $ys.Count
		
		$sumx = 0
		$sumy = 0
		$xs | ForEach-Object {
			$sumx += ($_ - $meanx) * ($_ - $meanx)
		}
		$ys | ForEach-Object {
			$sumy += ($_ - $meany) * ($_ - $meany)
		}
		$varX = $sumx / $xs.Count
		$varY = $sumy / $ys.Count
		#Write-Host "  $varX, $varY" -ForegroundColor Magenta
		if($varX -lt 2500 -and $varY -lt 3300) {
			Write-Host "=== $mov ($varX, $varY) ===" -ForegroundColor Yellow
			Display-Robots $robots
			Read-Host | Out-Null
		}
		$mov++
	}
}

#-------------------------------
$robots = [System.Collections.Generic.List[psobject]]::new()

Get-Content $InputFile | ForEach-Object {
	$startVelocity = [regex]::Matches($_, '-?\d+,-?\d+')
	$robot = [pscustomobject]@{
		Start = [long[]]($startVelocity[0].Value -split ',')
		Velocity = [long[]]($startVelocity[1].Value -split ',')
		Final = $null
	}
	[void]$robots.Add($robot)
}

if(-not $Part2) {
	Move-Robots $robots 100
	$quadrants = Test-Quadrant $robots
	$safetyFactor = 1
	foreach($key in $quadrants.Keys) {
		$safetyFactor *= $quadrants[$key]
	}

	Write-Host "Safety Factor: $safetyFactor"
	$robots
	return
}

Find-Tree $robots










