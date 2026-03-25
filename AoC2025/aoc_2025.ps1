#----------------------Day1------------------------------
function CountLandsOnZero {
	param($Rotations, $DebugFile="")

	$dbg = $false
	if($DebugFile -ne "" -and [System.IO.File]::Exists($DebugFile)) {rm $DebugFile;$dbg = $true}
	$count = 0;$dialPos = 50
	foreach($rot in $Rotations) {
		$direction = $rot[0]
		$distance = [int]($rot -split '^[L|R]')[1]
		if($dbg) {"Direction: $direction | Distance: $distance | Current: $dialPos | Count: $count" | Out-File $DebugFile -Append}
		$dialPos = if($direction -eq 'L') {($dialPos - $distance + 100) % 100} else {($dialPos + $distance) % 100}
		if($dbg) {"New Current: $dialPos" | Out-File $DebugFile -Append}
		if($dialPos -eq 0) {$count += 1}
	}
	$count
}

function CountPassesAndLandsOnZero {
	param($Rotations, $DebugFile = "")
	
	$dbg = $false
	if([System.IO.File]::Exists($DebugFile)) {rm $DebugFile;$dbg = $true}
	$count = 0
	$dialPos = 50

	foreach($rot in $Rotations) {
		$direction = $rot[0]
		$distance = [int]($rot -split '^[L|R]')[1]
		$signedDistance = if($direction -eq 'L') {-$distance} else {$distance}
		if($direction -eq 'L') {
			$fullPasses = [math]::Floor($distance / 100)
			$rem = $distance % 100
			$count += $fullPasses
			
			if($rem -gt $dialPos -and $dialPos -ne 0) {$count += 1}

			if($dbg) {
				"Current: $dialPos | Next Distance: $signedDistance | Full Passes: $fullPasses | Remainder: $rem | Total: $count"
				| Out-File $DebugFile -Append
			}

			$dialPos = ((($dialPos - $distance) % 100) + 100) % 100
		} else {
			$fullPasses = [math]::Floor($distance / 100)
			$rem = $distance % 100
			$count += $fullPasses
			$nextDialPos = ($dialPos + $distance) % 100
			if(($dialPos + $rem) -ge 100 -and $nextDialPos -ne 0) {$count += 1}

			if($dbg) {
				"Current: $dialPos | Next Distance: $signedDistance | Full Passes: $fullPasses | Remainder: $rem | Total: $count"
				| Out-File $DebugFile -Append
			}

			$dialPos = ($dialPos + $distance) % 100
		}
		
		if($dialPos -eq 0) {$count += 1}
	}
	if($dbg) {
		"Final Dial Pos: $dialPos | Total: $count" | Out-File $DebugFile -Append
	}
	$count
}

#---------------------Day2-----------------------------
function SumInvalidIDs {
	param($InputFile, $DebugFile="")
	
	$dbg = ResetDebugFile $DebugFile
	
	$values = (Get-Content $InputFile) -split ',' | % {$_split = $_ -split '-';[System.Tuple]::Create($_split[0],$_split[1])}
	[ulong]$invalidSum = 0
	foreach($hiLow in $values) {
		$low = [ulong]$hiLow.Item1
		$hi = [ulong]$hiLow.Item2
		for([ulong]$iid = $low; $iid -le $hi; $iid += 1) {
			$sid = "$iid"
			if($sid.Length % 2 -eq 1) {continue}
			$mid = $sid.Length / 2
			$lowArr = $sid[0..($mid-1)]
			$hiArr = $sid[$mid..($sid.Length-1)]
			$equals = $false
			for($i = 0; $i -lt $lowArr.Count; $i += 1) {
				$equals = $lowArr[$i] -eq $hiArr[$i]
				if(-not $equals) {break}
			}
			if($equals) {$invalidSum += $iid}
		}
	}
	
	$invalidSum
}

function SumInvalidIDs2 {
	param($InputFile)
	$pattern = '^(\d+?)\1+$'
	[ulong]$invalidSum = 0
	$values = (Get-Content $InputFile) -split ',' 
		| % {$_split = $_ -split '-';[System.Tuple]::Create($_split[0],$_split[1])}
	foreach($value in $values) {
		[ulong]$start,[ulong]$end = $value.Item1, $value.Item2
		for([ulong]$iid = $start; $iid -le $end; $iid += 1) {
			$sid = "$iid"
			if($sid -match $pattern) {$invalidSum += $iid}
		}
	}
	$invalidSum
}

#-------------------------Day3--------------------------------
function SumMaxJoltages {
	param($InputFile)
	
	$banks = Get-Content $InputFile
	$joltage = 0;
	foreach($bank in $banks) {
		$firstMax = [int]::Parse($bank[0])
		$secondMax = [int]::Parse($bank[1])
		for($i = 1; $i -lt $bank.Length-1; $i += 1) {
			$testVal = [int]::Parse($bank[$i])
			if($firstMax -lt $testVal) {
				$firstMax = $testVal
				$secondMax = [int]::Parse($bank[$i+1])
				continue
			}
			if($secondMax -lt $testVal) {
				$secondMax = $testVal
			}
		}
		if($secondMax -lt [int]::Parse($bank[-1])) {
			$secondMax = [int]::Parse($bank[-1])
		}
		$max = [int]::Parse("$firstMax$secondMax")
		$joltage += $max
	}
	$joltage
}

function SumMaxJoltages12 {
	param($InputFile)
	
	$banks = Get-Content $InputFile
	$totalJoltage = 0;
	foreach($bank in $banks) {
		$startPos = 0
		$joltage = '';
		
		0..11 |
			ForEach-Object {
				$skip = $bank.Length - $startPos - (12 - $joltage.Length)
				$hi = '0'
				$hiIdx = 0;
				$startPos..($startPos + $skip) | ForEach-Object {
					if($bank[$_] -gt $hi) {
						$hi = $bank[$_]
						$hiIdx = $_
					}
				}
				$joltage += $hi
				$startPos = $hiIdx + 1
			}
		$totalJoltage += [long]::Parse($joltage)
	}
	$totalJoltage
}

#--------------------------Day4-------------------------------
function CountMovableRolls {
	param($InputFile)
	<#
	Can select a roll if next to < 4 adjacent rolls.
	For a [i][j] array for any row that is not the top or bottom and not in the first or last column then:
		[current-1][current-1] ->	upper left
		[current-1][current] ->		upper
		[current-1][current+1] ->	upper right
		[current][current-1] ->		left
		etc...
	#>
	$rollGrid = New-Object -TypeName System.Collections.ArrayList
	Get-Content $InputFile
		| ForEach-Object {
			$rollGrid.Add($_.ToCharArray()) | Out-Null
		}
	$rowCount = $rollGrid.Count
	$colCount = $rollGrid[0].Count
	$movableRolls = 0
	for($row = 0; $row -lt $rowCount; $row++) {
		for($col = 0; $col -lt $colCount; $col++) {
			if($rollGrid[$row][$col] -eq '.') {continue}
			# Check corner cases.
			$topLeft = ($row -eq 0) -and ($col -eq 0)
			$topRight = ($row -eq 0) -and ($col -eq $colCount - 1)
			$bottomLeft = ($row -eq $rowCount - 1) -and ($col -eq 0)
			$bottomRight = ($row -eq $rowCount - 1) -and ($col -eq $colCount - 1)
			if($topLeft -or $topRight -or $bottomLeft -or $bottomRight) {$movableRolls++; continue}
			
			$adjacent = 0
			if($row -eq 0) {
				$adjacent += OccursLeftOrRight $rollGrid $row $col
				$adjacent += OccursInRow $rollGrid ($row + 1) $col
			}
			elseif($row -eq $rowCount - 1) {
				$adjacent += OccursLeftOrRight $rollGrid $row $col
				$adjacent += OccursInRow $rollGrid ($row - 1) $col
			}			
			elseif($col -eq 0) {
				$adjacent += OccursInColumn $rollGrid $row ($col + 1)
				$adjacent += OccursTopOrBottom $rollGrid $row $col
			}
			elseif($col -eq $colCount - 1) {
				$adjacent += OccursInColumn $rollGrid $row ($col - 1)
				$adjacent += OccursTopOrBottom $rollGrid $row $col
			} else {
				$adjacent += OccursInRow $rollGrid ($row - 1) $col
				$adjacent += OccursInRow $rollGrid ($row + 1) $col
				$adjacent += OccursLeftOrRight $rollGrid $row $col
			}
			if($adjacent -gt 3) {continue}
			else {
				$movableRolls++
			}
		}
	}
	$movableRolls
}

function CountMovableRolls2 {
	param($InputFile)
	
	$rollGrid = New-Object -TypeName System.Collections.ArrayList
	Get-Content $InputFile
		| ForEach-Object {
			$rollGrid.Add($_.ToCharArray()) | Out-Null
		}
	$rowCount = $rollGrid.Count
	$colCount = $rollGrid[0].Count

	$removals = New-Object -TypeName 'System.Collections.Generic.Dictionary[string, int]'
	for($row = 0; $row -lt $rowCount; $row++) {
		for($col = 0; $col -lt $colCount; $col++) {
			$removals["$row;$col"] = $false
		}
	}
	$totalMovable = 0
	$loop = 0
	do {
		$movableRolls = 0
		"Loop $loop"
		$loop++
		for($row = 0; $row -lt $rowCount; $row++) {
			for($col = 0; $col -lt $colCount; $col++) {
				if($rollGrid[$row][$col] -eq '.') {continue}
				# Check corner cases.
				$topLeft = ($row -eq 0) -and ($col -eq 0)
				$topRight = ($row -eq 0) -and ($col -eq $colCount - 1)
				$bottomLeft = ($row -eq $rowCount - 1) -and ($col -eq 0)
				$bottomRight = ($row -eq $rowCount - 1) -and ($col -eq $colCount - 1)
				if($topLeft -or $topRight -or $bottomLeft -or $bottomRight) {
					$movableRolls++
					$removals["$row;$col"] = $true
					continue
				}
				
				$adjacent = 0
				if($row -eq 0) {
					$adjacent += OccursLeftOrRight $rollGrid $row $col
					$adjacent += OccursInRow $rollGrid ($row + 1) $col
				}
				elseif($row -eq $rowCount - 1) {
					$adjacent += OccursLeftOrRight $rollGrid $row $col
					$adjacent += OccursInRow $rollGrid ($row - 1) $col
				}			
				elseif($col -eq 0) {
					$adjacent += OccursInColumn $rollGrid $row ($col + 1)
					$adjacent += OccursTopOrBottom $rollGrid $row $col
				}
				elseif($col -eq $colCount - 1) {
					$adjacent += OccursInColumn $rollGrid $row ($col - 1)
					$adjacent += OccursTopOrBottom $rollGrid $row $col
				} else {
					$adjacent += OccursInRow $rollGrid ($row - 1) $col
					$adjacent += OccursInRow $rollGrid ($row + 1) $col
					$adjacent += OccursLeftOrRight $rollGrid $row $col
				}
				if($adjacent -le 3) {
					$movableRolls++
					$removals["$row;$col"] = $true
				}
			}
		}
		
		for($row = 0; $row -lt $rowCount; $row++) {
			for($col = 0; $col -lt $colCount; $col++) {
				if($removals["$row;$col"] -and $rollGrid[$row][$col] -eq '@') {
					$rollGrid[$row][$col] = '.'
				}
			}
		}
		$totalMovable += $movableRolls
	} while ($movableRolls -ne 0)
	$totalMovable
}

#--------------------------Day5------------------------------
function MatchFreshFood {
	param($InputFile)
	
	$ranges = Get-Content $InputFile
		| ForEach-Object {
			if($_ -like '*-*') {
				[pscustomobject]@{
					Low = [ulong]::Parse(($_ -split '-')[0])
					High = [ulong]::Parse(($_ -split '-')[1])
				}
			}
		}
	$IDs = Get-Content $InputFile
		| ForEach-Object {
			if($_ -notlike '*-*' -and $_ -ne '') {
				[pscustomobject]@{
					ID = [ulong]::Parse($_)
				}
			}
		}
	$count = 0
	foreach($id in $IDs) {
		foreach($range in $ranges) {
			#"ID: $($id.ID) | [$($range.Low)..$($range.High)]"
			if($id.ID -ge $range.Low -and $id.ID -le $range.High) {$count++; break}
		}
	}
	$count
}

function MatchFreshFood2 {
	param($InputFile)


	$ranges = Get-Content $InputFile
		| ForEach-Object {
			if($_ -like '*-*') {
				[pscustomobject]@{
					Low = [ulong]::Parse(($_ -split '-')[0])
					High = [ulong]::Parse(($_ -split '-')[1])
				}
			}
		}
		| Sort-Object -Property Low

	$count = 0
	$extendedRange = [pscustomobject]@{
		Low = [ulong]0
		High = [ulong]0
	}
	$ranges
		| ForEach-Object {
			$current = $_
			if($extendedRange.Low -eq 0 -and $extendedRange.High -eq 0) {
				$extendedRange.Low = $current.Low
				$extendedRange.High = $current.High
			} elseif($extendedRange.High -lt $current.Low) {
				$count += ($extendedRange.High - $extendedRange.Low) + 1
				$extendedRange.Low = $current.Low
				$extendedRange.High = $current.High
			} elseif($extendedRange.High -lt $current.High) {
				$extendedRange.High = $current.High
			}
		}
	$count += ($extendedRange.High - $extendedRange.Low) + 1
	$count
}

#------------------------Day6-----------------------------
function CephalopodMath {
	param($InputFile)
	
	$lines = [System.Collections.Generic.List[string]]::new()
	Get-Content $InputFile
		| ForEach-Object {
			$lines.Add($_) | Out-Null
		}
	$numberRowsCount = $lines.Count - 2
	$addMult = '+*'.ToCharArray()
	$opIndex = 0
	$ops = $lines[-1]
	$total = 0
	$reachedLastOp = $false
	while(-not $reachedLastOp) {
		$op = $ops[$opIndex]
		$nextOpIndex = $ops.IndexOfAny($addMult, $opIndex + 1)
		$numLen = if($nextOpIndex -eq -1) {
			$reachedLastOp = $true
			($lines[-1].Length - $opIndex)
		} else {
			($nextOpIndex - $opIndex - 1)
		}
		$subTotal = $op -eq '+' ? 0 : 1
		for($row = 0; $row -le $numberRowsCount; $row++) {
			$strNum = ''
			# Parse columns.
			for($col = $opIndex; $col -lt ($numLen + $opIndex); $col++) {
				if($lines[$row][$col] -ne ' ') {
					$strNum += $lines[$row][$col]
				}
			}
			# Add or multiply
			$num = [long]::Parse($strNum)
			if($op -eq '+') {
				$subTotal += $num
			} else {
				$subTotal *= $num
			}
		}
		$opIndex = $nextOpIndex
		$total += $subTotal
	}
	$total
}

function CephalopodMath2 {
	param($InputFile)
	
	$lines = [System.Collections.Generic.List[string]]::new()
	Get-Content $InputFile
		| ForEach-Object {
			$lines.Add($_) | Out-Null
		}
	$numberRowsCount = $lines.Count - 2
	$addMult = '+*'.ToCharArray()
	$ops = $lines[-1]
	$opIndex = $ops.LastIndexOfAny($addMult)
	$total = 0
	
	$reachedFirstOp = $false
	while(-not $reachedFirstOp) {
		$op = $ops[$opIndex]
		$prevOpIndex = $ops.IndexOfAny($addMult, $opIndex + 1)
		if($prevOpIndex -eq -1) {
			$prevOpIndex = $lines[-1].Length
			$colMaxIndex = $prevOpIndex - 1
		} else {
			$colMaxIndex = $prevOpIndex - 2
		}
		$debug = ''
		$subTotal = $op -eq '+' ? 0 : 1
		for($col = $colMaxIndex; $col -ge $opIndex; $col--) {
			$strNum = ''
			# Parse columns.
			for($row = 0; $row -le $numberRowsCount; $row++) {
				if($lines[$row][$col] -ne ' ') {
					$strNum += $lines[$row][$col]
				}
			}
			# Add or multiply
			$num = [long]::Parse($strNum)
			if($op -eq '+') {
				$subTotal += $num
			} else {
				$subTotal *= $num
			}
			$debug += "$strNum $op"
		}
		#"$debug | Sub: $subTotal | Total: $total | i: $opIndex"
		if($opIndex -ne 0) {
			$opIndex = $ops.LastIndexOfAny($addMult, $opIndex - 1)
		} else {
			$reachedFirstOp = $true
		}
		$total += $subTotal
	}
	$total
}

#------------------------Day7------------------------------
function BeamSplitter {
	param($InputFile)
	
	# Set jagged array with rows and columns.
	# Set separate array the size of one line to all zeroes.
	# Look through each line and if we hit a splitter we
	# set that index position to 0 and the one before and after to 1.
	
	$diagram = [System.Collections.Generic.List[char[]]]::new()
	Get-Content $InputFile
		| ForEach-Object {
			$diagram.Add($_.ToCharArray()) | Out-Null
		}
	$beams = @(0) * $diagram[0].Length
	$i = $diagram[0].IndexOf([char]'S')
	$beams[$i] = 1
	$splits = 0
	for($row = 1; $row -lt $diagram.Count; $row++) {
		for($col = 0; $col -lt $diagram[0].Length; $col++) {
			if($diagram[$row][$col] -eq '^' -and $beams[$col] -ge 1) {
				$splits++
				# Check left
				$beams[$col - 1] += $beams[$col]
				#Check right
				$beams[$col + 1] += $beams[$col]
				
				$beams[$col] = 0
			}
		}
	}
	$sum = 0
	foreach($beam in $beams) {
		$sum += $beam
	}
	#$diagram | ForEach-Object {$_ -join ''}
	#$beams -join ''
	"Total: $sum | Times Split: $splits"
}

#-----------------------Day8---------------------------------
function CircuitJunctions {
	param($InputFile, [switch]$Testing, [switch]$Part2)

	$junctions = Get-Content $InputFile
		| ForEach-Object {
			$x,$y,$z = $_ -split ','
			[pscustomobject]@{
				x = [ulong]$x
				y = [ulong]$y
				z = [ulong]$z
			}
		}
	$circuits_distances = [System.Collections.ArrayList]::new()
	for($i = 0; $i -lt $junctions.Count - 1; $i++) {
		for($j = $i + 1; $j -lt $junctions.Count; $j++) {
			$distance = StraightLineDistanceSquared $junctions[$i] $junctions[$j]
			$tuple = [valuetuple]::Create($distance, @($i,$j))
			$circuits_distances.Add($tuple) | Out-Null
		}
	}
	$circuits = $circuits_distances | Sort-Object Item1 | Select-Object -First ($Part2 ? $circuits_distances.Count : $Testing ? 10 : 1000)
	
	$links = 0
	$setList = [System.Collections.ArrayList]::new()
	$c1, $c2
	
	foreach($circuit in $circuits) {
		$hasConnection = $false
		for($i = 0; $i -lt $setList.Count; $i++) {
			$set = [System.Collections.Generic.SortedSet[int]]$setList[$i]
			$c1,$c2 = $circuit.Item2[0], $circuit.Item2[1]
			if($set.Contains($c1) -or $set.Contains($c2)) {
				$hasConnection = $true
				$set.Add($c1) | Out-Null
				$set.Add($c2) | Out-Null
			}
		}
		if(-not $hasConnection) {
			$set = [System.Collections.Generic.SortedSet[int]]::new([int[]]$circuit.Item2)
			$setList.Add($set) | Out-Null
		}
	}
	$merged = $true
	while($merged) {
		$merged = $false
		for($i = 0; $i -lt $setList.Count - 1; $i++) {
			$set = [System.Collections.Generic.SortedSet[int]]$setList[$i]
			for($j = $i + 1; $j -lt $setList.Count; $j++) {
				if($setList[$j].Count -eq 0) {continue}
				if($set.Overlaps([int[]]$setList[$j])) {
					$merged = $true
					$set.UnionWith([int[]]$setList[$j])
					$setList[$j].Clear()
				}
			}
		}
	}
	if($Testing) {
		$setList
			| ForEach-Object {
				if($_.Count -ne 0) {
					"[$($_ -join ' ')]"
				}
			}
	}
	$high,$middle,$low = 0,0,0
	$setList
		| ForEach-Object {
			if($_.Count -gt $high) {
				$low = $middle
				$middle = $high
				$high = $_.Count
			}
			elseif($_.Count -gt $middle) {
				$low = $middle
				$middle = $_.Count
			}
			elseif($_.Count -gt $low) {$low = $_.Count}
		}
	$high * $middle * $low | Out-Host
	$setList
}

function CircuitJunctions2 {
	param($InputFile)
	
	$junctions = Get-Content $InputFile
		| ForEach-Object {
			$x,$y,$z = $_ -split ','
			[pscustomobject]@{
				x = [ulong]$x
				y = [ulong]$y
				z = [ulong]$z
			}
		}
	$circuits_distances =
		for($i = 0; $i -lt $junctions.Count - 1; $i++) {
			for($j = $i + 1; $j -lt $junctions.Count; $j++) {
				$distance = StraightLineDistanceSquared $junctions[$i] $junctions[$j]
				[pscustomobject]@{
					Distance = $distance
					Junctions = @($i, $j)
				}
			}
		}
	$circuits_distances = $circuits_distances | Sort-Object -Property Distance
	$circuits = [System.Collections.Generic.List[System.Collections.Generic.HashSet[int]]]::new()
	0..($junctions.Count - 1) | ForEach-Object {
		$circ = [System.Collections.Generic.HashSet[int]]::new()
		$circ.Add($_) | Out-Null
		$circuits.Add($circ) | Out-Null
	}
	"Process circuits..."
	$dist = 0
	while($circuits.Count -gt 1) {
		"Circuits remaining: $($circuits.Count)"
		[int]$c1 = $circuits_distances[$dist].Junctions[0]
		[int]$c2 = $circuits_distances[$dist].Junctions[1]
		$dist++
		[int]$ci1 = FindCircuits $circuits $c1
		[int]$ci2 = FindCircuits $circuits $c2
		if($ci1 -ne $ci2) {
			$circuits[$ci2]
				| ForEach-Object {
					$circuits[$ci1].Add($_) | Out-Null
				}
			$circuits.RemoveAt($ci2)
		}
		#PrintCircuits $circuits
		#Read-Host | Out-Null
	}
	$junctions[$c1].x * $junctions[$c2].x
}

#-----------------------------Day9----------------------------
function LargestRedTiles {
	param($InputFile, [switch]$TestRun)
	$redTiles =
		Get-Content $InputFile
			| ForEach-Object {
				[pscustomobject]@{
					Row = [int](($_ -split ',')[1])
					Col = [int](($_ -split ',')[0])
				}
			}
			| Sort-Object -Property Row, Col
	if($TestRun) {
		$redTiles
			| ForEach-Object {
				"[$($_.Col), $($_.Row)]"
			}
	}

	$maxArea = 1
	$allAreas = [System.Collections.Generic.List[psobject]]::new()
	for($i = 0; $i -lt $redTiles.Count - 1; $i++) {
		$square = $redTiles[$i]
		for($j = $i + 1; $j -lt $redTiles.Count; $j++) {
			$otherSquare = $redTiles[$j]
			$len = $otherSquare.Row - $square.Row + 1
			$width = [Math]::Abs($otherSquare.Col - $square.Col) + 1
			if($TestRun) {
				$cur, $next = "[$($square.Col), $($square.Row)]", "[$($otherSquare.Col), $($otherSquare.Row)]"
				"Max Area: $maxArea | Next: $next | Current: $cur | Len: $len | Width: $width | Area: $($len * $width)"
			}
			$maxArea = ($maxArea -lt ($len * $width)) ? $len * $width : $maxArea
			$allAreas.Add([pscustomobject]@{Area=($len * $width)});
		}
	}
	"Max Area: $maxArea"
}

function LargestRedTiles2 {
    [CmdletBinding()]
    param($InputFile)
    
    
    "Reading vertices..."
    $startTime = Get-Date
    
    $originalVertices = Get-Content $InputFile | ForEach-Object {
        $col, $row = [int[]]($_ -split ',')
        [pscustomobject]@{ Col = $col; Row = $row }
    }
    
    $n = $originalVertices.Count
    Write-Host "Found $n vertices"
    
    # Compress coordinates
    "Compressing coordinates..."
    $uniqueCols = $originalVertices | Select-Object -ExpandProperty Col | Sort-Object -Unique
    $uniqueRows = $originalVertices | Select-Object -ExpandProperty Row | Sort-Object -Unique
    
    $numCols = $uniqueCols.Count
    $numRows = $uniqueRows.Count
    Write-Host "Compressed to $numCols unique cols × $numRows unique rows"
    
    # Create mapping dictionaries
    $colToComp = @{}
    for($i = 0; $i -lt $numCols; $i++) {
        $colToComp[$uniqueCols[$i]] = $i
    }
    
    $rowToComp = @{}
    for($i = 0; $i -lt $numRows; $i++) {
        $rowToComp[$uniqueRows[$i]] = $i
    }
    
    # Compress vertices
    $compVertices = $originalVertices | ForEach-Object {
        [pscustomobject]@{
            Col = $colToComp[$_.Col]
            Row = $rowToComp[$_.Row]
        }
    }
    
    $filledTiles = @{}
    
    # First, add all boundary points
    for($i = 0; $i -lt $n; $i++) {
        $p1 = $compVertices[$i]
        $p2 = $compVertices[($i + 1) % $n]
        
        if ($p1.Col -eq $p2.Col) {
            # Vertical edge
            $minR = [Math]::Min($p1.Row, $p2.Row)
            $maxR = [Math]::Max($p1.Row, $p2.Row)
            for($r = $minR; $r -le $maxR; $r++) {
                $filledTiles["$r,$($p1.Col)"] = $true
            }
        } else {
            # Horizontal edge
            $minC = [Math]::Min($p1.Col, $p2.Col)
            $maxC = [Math]::Max($p1.Col, $p2.Col)
            for($c = $minC; $c -le $maxC; $c++) {
                $filledTiles["$($p1.Row),$c"] = $true
            }
        }
    }
    
    # Then, fill interior using scanline
    for($compRow = 0; $compRow -lt $numRows; $compRow++) {
        # Find all vertical edges that this row crosses
        $crossings = [System.Collections.Generic.List[int]]::new()
        
        for($i = 0; $i -lt $n; $i++) {
            $p1 = $compVertices[$i]
            $p2 = $compVertices[($i + 1) % $n]
            
            # Only consider vertical edges
            if ($p1.Col -ne $p2.Col) { continue }
            
            $minR = [Math]::Min($p1.Row, $p2.Row)
            $maxR = [Math]::Max($p1.Row, $p2.Row)
            
            # Row crosses edge if: minR < compRow <= maxR
            if ($minR -lt $compRow -and $compRow -le $maxR) {
                $crossings.Add($p1.Col)
            }
        }
        
        $crossings.Sort()
        
        # Fill between pairs of crossings
        for($i = 0; $i -lt $crossings.Count - 1; $i += 2) {
            $leftC = $crossings[$i]
            $rightC = $crossings[$i + 1]
            for($c = $leftC; $c -le $rightC; $c++) {
                $filledTiles["$compRow,$c"] = $true
            }
        }
    }
    
    Write-Host "Filled $($filledTiles.Count) tiles"
    $setupTime = ((Get-Date) - $startTime).TotalSeconds
    Write-Host "Setup time: $([math]::Round($setupTime, 2))s"
    
    # Test rectangles - check all vertex pairs as diagonal corners
    "Building and testing candidate rectangles..."
    $bestArea = 0
    $bestRect = $null
    $checked = 0
    $testStart = Get-Date
    
    for($i = 0; $i -lt $n - 1; $i++) {
        if ($i % 50 -eq 0) {
            $elapsed = ((Get-Date) - $testStart).TotalSeconds
            Write-Host "  Processing vertex $i of $n ($([math]::Round($elapsed, 1))s, best so far: $bestArea)"
        }
        
        $v1 = $compVertices[$i]
        for($j = $i + 1; $j -lt $n; $j++) {
            $checked++
            $v2 = $compVertices[$j]
            
			$r1 = [Math]::Min($v1.Row, $v2.Row)
            $c1 = [Math]::Min($v1.Col, $v2.Col)
            $r2 = [Math]::Max($v1.Row, $v2.Row)
            $c2 = [Math]::Max($v1.Col, $v2.Col)
            
            # Calculate actual area first for early pruning
            $actualCol1 = $uniqueCols[$c1]
            $actualCol2 = $uniqueCols[$c2]
            $actualRow1 = $uniqueRows[$r1]
            $actualRow2 = $uniqueRows[$r2]
            $actualArea = ($actualCol2 - $actualCol1 + 1) * ($actualRow2 - $actualRow1 + 1)
            
            # Skip if can't beat best
            if ($actualArea -le $bestArea) {
                continue
            }
            
            # Check if all compressed tiles are filled
            $valid = $true
            for($row = $r1; $row -le $r2; $row++) {
                for($col = $c1; $col -le $c2; $col++) {
                    if (-not $filledTiles.ContainsKey("$row,$col")) {
                        $valid = $false
                        break
                    }
                }
                if (-not $valid) { break }
            }
            
            if ($valid) {
                $bestArea = $actualArea
                $bestRect = @{
                    R1 = $r1; C1 = $c1; R2 = $r2; C2 = $c2
                }
                Write-Host "`n  New best! Area: $bestArea"
                Write-Host "    Original: (col=$actualCol1, row=$actualRow1) to (col=$actualCol2, row=$actualRow2)"
            }
        }
    }
    
    $totalTime = ((Get-Date) - $startTime).TotalSeconds
    
    if ($bestRect) {
        $r1, $c1, $r2, $c2 = $bestRect.R1, $bestRect.C1, $bestRect.R2, $bestRect.C2
        Write-Host "  Area: $bestArea"
        Write-Host "  Original coordinates: (col=$($uniqueCols[$c1]), row=$($uniqueRows[$r1])) to (col=$($uniqueCols[$c2]), row=$($uniqueRows[$r2]))"
        Write-Host "  Compressed dimensions: $(($c2 - $c1 + 1)) × $(($r2 - $r1 + 1)) cells"
        Write-Host "  Total time: $([math]::Round($totalTime, 2))s"
        Write-Host "  Tested $checked rectangle pairs"
        
        $bestArea | Write-Output
    } else {
        Write-Host "`nNo valid rectangle found"
        0 | Write-Output
    }
}

#-------------------------------Day10---------------------------
#------------failed------------------
function TurnOnMachines {
	param($InputFile)
	
	$machines = Get-Content $InputFile | ForEach-Object {
		$s = ([regex]::Match($_, '\[([^\]]+)\]')).Groups[1].Value
		$Indicators = $s.ToCharArray() | ForEach-Object {
			$_ -eq '#'
		}
		$Buttons = [regex]::Matches($_, '\(([^)]+)\)') | ForEach-Object {
			, [int[]]($_.Groups[1].Value -split ',')
		}
		$Joltages = [int[]](([regex]::Match($_, '\{([^}]+)\}')).Groups[1].Value -split ',')
		[pscustomobject]@{Indicators=$Indicators;Buttons=$Buttons;Joltages=$Joltages}
	}
	
	function Set-Indicators {
		param($indicators, $button)
		foreach($b in $button) {
			$indicators[$b] = -not $indicators[$b]
		}
	}
	
	function Test-IndicatorsMatch {
		param($indicators, $other)
		($indicators -join '') -eq ($other -join '')
	}
	
	function Build-Indicators {
		param($IndicatorCount)
		
		@($false) * $IndicatorCount
	}
	
	$smallesCounts = [System.Collections.Generic.List[int]]::new()
	foreach($machine in $machines) {
		$n = 1
		while($n -lt $machine.Indicators.Count) {
			$indicators = Build-Indicators $machine.Indicators.Count
			for($i = 0; $i -lt
	}
	$sum = ($smallesCounts | Measure-Object -Sum).Sum
	Write-Host "Sum of lowest button presses: $sum" -ForeGroundColor Green
}

#------------------------Helper Functions------------------------
function PrintCircuits {
	param($circuits)
	
	if($circuits.Count -eq 1) {
		"[$circuits]"
	} else {
		$circuits | ForEach-Object {
			"[$($_ -join ', ')]"
		}
	}
}

function FindCircuits {
	param([System.Collections.Generic.List[System.Collections.Generic.HashSet[int]]]$circuits, $circuitIndex)
	for($i = 0; $i -lt $circuits.Count; $i++) {
		if($circuits[$i].Contains($circuitIndex)) {
			return $i
		}
	}
	$null
}
function StraightLineDistanceSquared {
	param($p, $q)
	
	[ulong]$xDelta = ($p.x - $q.x) * ($p.x - $q.x)
	[ulong]$yDelta = ($p.y - $q.y) * ($p.y - $q.y)
	[ulong]$zDelta = ($p.z - $q.z) * ($p.z - $q.z)
	
	$xDelta + $yDelta + $zDelta
}
function OccursInRow {
	param($grid, $r, $c)
	
	$occurs = 0
	$occurs = $grid[$r][($c - 1)..($c + 1)] | Where-Object {$_ -eq '@'} | Group-Object | Select-Object -ExpandProperty Count
	$occurs
}

function OccursLeftOrRight {
	param($grid, $r, $c)
	
	$occurs = 0
	$occurs = $grid[$r][$c - 1], $grid[$r][$c + 1] |
		Where-Object {$_ -eq '@'} | Group-Object | Select-Object -ExpandProperty Count
	
	$occurs
}

function OccursTopOrBottom {
	param($grid, $r, $c)
	
	$occurs = 0
	$occurs = $grid[$r - 1][$c], $grid[$r + 1][$c] | 
		Where-Object {$_ -eq '@'} | Group-Object | Select-Object -ExpandProperty Count
	$occurs
}

function OccursInColumn {
	param($grid, $r, $c)
	
	$occurs = 0
	$occurs = $grid[$r - 1][$c], $grid[$r][$c], $grid[$r + 1][$c]
		| Where-Object {$_ -eq '@'} | Group-Object | Select-Object -ExpandProperty Count
	
	$occurs
}

function ResetDebugFile {
	param($DebugFile)
	
	if([System.IO.File]::Exists($DebugFile)) {
		Remove-Item $DebugFile
		$true
	} else {
		$false
	}
}

