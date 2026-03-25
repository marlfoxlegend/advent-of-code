param($InputFile, [switch]$Display)


function Write-Boxes {
	param($matrix, $file, $movement)

	$s = "Moved $movement`n"
	foreach($row in $matrix) {
		$s += "$row`n"
	}
	Out-File -InputObject $s -Path $file -Append
}

function Display-Boxes {
	param($matrix)

	foreach($row in $matrix) {
		if($row.ToCharArray() -contains '@') {
			Write-Host "$row" -ForegroundColor Yellow
		} else {
			Write-Host "$row"
		}
	}
}

function Push-Boxes {
	param($matrix, $movements, $startPos)

	$x, $y = $startPos
	foreach($move in $movements.ToCharArray()) {
		$move = [string]$move
		$direction = $null
		switch($move) {
			'^' { $direction = @(0,-1); break }
			'v' { $direction = @(0,1); break }
			'<' { $direction = @(-1,0); break }
			'>' { $direction = @(1,0); break }
		}
		$dx = $x + $direction[0]
		$dy = $y + $direction[1]
		if($matrix[$dy][$dx] -eq '.') {
			$matrix[$y][$x] = '.'
			$matrix[$dy][$dx] = '@'
			$x = $dx
			$y = $dy
		} else {
			if(Push-Box $matrix $direction @($x, $y)) {
				$x = $dx
				$y = $dy
			}
		}
		#Write-Host "Moved: $move" -ForegroundColor Cyan
		#Display-Boxes $matrix
		#Read-Host | Out-Null
	}
}

function Push-Box {
	param($matrix, $direction, $currentPos)

	$x, $y = $currentPos
	$dx = $x + $direction[0]
	$dy = $y + $direction[1]

	while($matrix[$dy][$dx] -eq 'O') {
		$dx += $direction[0]
		$dy += $direction[1]
	}
	if($matrix[$dy][$dx] -eq '.') {
		$matrix[$dy][$dx] = 'O'
		$matrix[$y][$x] = '.'
		$newX = $x + $direction[0]
		$newY = $y + $direction[1]
		$matrix[$newY][$newx] = '@'
		return $true
	}

	$false
}

function Push-BigBoxes {
	param($matrix, $movements, $startPos)

	$x, $y = $startPos
	$counter = 1
	foreach($move in $movements.ToCharArray()) {
		$move = [string]$move
		$direction = $null
		switch($move) {
			'^' { $direction = @(0,-1); break }
			'v' { $direction = @(0,1); break }
			'<' { $direction = @(-1,0); break }
			'>' { $direction = @(1,0); break }
		}
		$dx = $x + $direction[0]
		$dy = $y + $direction[1]
		if($matrix[$dy][$dx] -eq '.') {
			$matrix[$y][$x] = '.'
			$matrix[$dy][$dx] = '@'
			$x = $dx
			$y = $dy
		}
		elseif($matrix[$dy][$dx] -eq '[' -or $matrix[$dy][$dx] -eq ']') {
			if($direction[1] -ne 0) {
				$boxX = $matrix[$dy][$dx] -eq '[' ? $dx : $dx - 1
				if(Test-BigBoxVertical $matrix $direction $boxX, $dy) {
					Push-BigBoxVertical $matrix $direction @($boxX, $dy)
					$matrix[$y][$x] = '.'
					$matrix[$dy][$dx] = '@'
					$x = $dx
					$y = $dy
				}
			} else {
				if(Push-BigBoxSideways $matrix $direction $dx, $dy) {
					$matrix[$y][$x] = '.'
					$matrix[$dy][$dx] = '@'
					$x = $dx
					$y = $dy
				}
			}
		}
		if($Display) {
			Write-Host "Moved: $move ($counter)" -ForegroundColor Cyan
			Display-Boxes $matrix
			Read-Host | Out-Null
			$counter++
		}
	}
}

function Push-BigBoxSideways {
	param($matrix, $direction, $currentPos)
	$x, $y = $currentPos

	if($direction[1] -ne 0) { Write-Host "Bad sideways direction $direction"; return $false }
	$dx = $x + $direction[0]
	$dy = $y + $direction[1]
	$dir = $direction[0]
	while($matrix[$dy][$dx] -eq ']' -or $matrix[$dy][$dx] -eq '[') {
		$dx += $dir
	}
	if($matrix[$dy][$dx] -eq '#') { return $false }
	while($dx -ne $x) {
		$matrix[$dy][$dx] = $matrix[$dy][$dx - $dir]
		$dx -= $dir
	}
	$matrix[$y][$x] = '.'
	$true
}

function Push-BigBoxVertical {
    param($matrix, $direction, $currentPos)
    $x, $y = $currentPos
    $dy = $y + $direction[1]

    # Recurse left column if it has a box
    if($matrix[$dy][$x] -eq '[') {
        Push-BigBoxVertical $matrix $direction @($x, $dy)
    } elseif($matrix[$dy][$x] -eq ']') {
        Push-BigBoxVertical $matrix $direction @(($x - 1), $dy)
    }

    # Recurse right column if it has a DIFFERENT box
    if($matrix[$dy][$x + 1] -eq '[') {
        Push-BigBoxVertical $matrix $direction @(($x + 1), $dy)
    } elseif($matrix[$dy][$x + 1] -eq ']') {
        Push-BigBoxVertical $matrix $direction @($x, $dy)
    }

    # Always move this box
    $matrix[$dy][$x] = '['
    $matrix[$dy][$x + 1] = ']'
    $matrix[$y][$x] = '.'
    $matrix[$y][$x + 1] = '.'
}

function Test-BigBoxVertical {
	param($matrix, $direction, $currentPos)

    $x, $y = $currentPos
    $dy = $y + $direction[1]
	#$left = $matrix[$y][$x]
	#$right = $matrix[$y][$x + 1]
	#$uleft = $matrix[$dy][$x]
	#$uright = $matrix[$dy][$x + 1]
	#Write-Host "($currentPos) $left $right -> ($x $dy) $uleft $uright" -ForegroundColor DarkYellow
	if($matrix[$dy][$x] -eq '.' -and $matrix[$dy][$x + 1] -eq '.') { return $true }
	if($matrix[$dy][$x] -eq '#' -or $matrix[$dy][$x + 1] -eq '#') { return $false }
	
	$valid = $true
    # Recurse left column if it has a box
    if($matrix[$dy][$x] -eq '[') {
        $valid = $valid -and (Test-BigBoxVertical $matrix $direction $x, $dy)
    }
	elseif($matrix[$dy][$x] -eq ']') {
        $valid = $valid -and (Test-BigBoxVertical $matrix $direction ($x - 1), $dy)
    }
	# Recurse right column if it has a DIFFERENT box
	if($matrix[$dy][$x + 1] -eq '[') {
		$valid = $valid -and (Test-BigBoxVertical $matrix $direction ($x + 1), $dy)
	}
	
	
	$valid
}

#-----------------------------------
$lines = Get-Content $InputFile
$grid = $lines | ForEach-Object {
	if($_ -ne '' -and $_[0] -notmatch '\<|\>|\^|v') { $_ }
}
$movements = $lines | ForEach-Object {
	if($_ -ne '' -and $_[0] -match '\<|\>|\^|v') { $_ }
}
$movements = $movements -join ''
$matrix1 = [string[][]]::new($grid.Count, $grid[0].Length)
$startPos = $null
for($y = 0; $y -lt $grid.Count; $y++) {
	for($x = 0; $x -lt $grid[0].Length; $x++) {
		$matrix1[$y][$x] = [string]($grid[$y][$x])
		if($matrix1[$y][$x] -eq '@') { $startPos = @($x, $y) }
	}
}

#Display-Boxes $matrix1
Push-Boxes $matrix1 $movements $startPos
$gps = 0

for($y = 0; $y -lt $matrix1.Count; $y++) {
	for($x = 0; $x -lt $matrix1[0].Count; $x++) {
		if($matrix1[$y][$x] -eq 'O') {
			$gps += $y * 100 + $x
		}
	}
}
$gps

$matrix2 = [string[][]]::new($grid.Count, $grid[0].Length * 2)
$startPos = $null
for($y = 0; $y -lt $grid.Count; $y++) {
	$xblock = 0
	for($x = 0; $x -lt $grid[0].Length; $x++) {
		$ch = [string]($grid[$y][$x])
		$matrix2[$y][$x + $xblock] = $ch
		switch($ch) {
			'#' { $matrix2[$y][$x + $xblock + 1] = $ch; break }
			'O' {
				$matrix2[$y][$x + $xblock] = '['
				$matrix2[$y][$x + $xblock + 1] = ']'
				break
			}
			'.' { $matrix2[$y][$x + $xblock + 1] = $ch; break }
			'@' {
				$matrix2[$y][$x + $xblock + 1] = '.'
				$startPos = @(($x + $xblock),$y)
				break
			}
		}
		$xblock++
	}
}

Push-BigBoxes $matrix2 $movements $startPos

$gps = 0

for($y = 0; $y -lt $matrix2.Count; $y++) {
	for($x = 0; $x -lt $matrix2[0].Count; $x++) {
		if($matrix2[$y][$x] -eq '[') {
			$gps += $y * 100 + $x
		}
	}
}
$gps















