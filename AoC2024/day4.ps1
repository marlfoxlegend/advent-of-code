param($InputFile)

$SEARCH_WORD = 'XMAS'

function Look-Backward {
	param([char[][]]$Puzzle, $Row, $Col)

	$word = ''
	$stop = $Col - $SEARCH_WORD.Length + 1
	for($k = $Col; $k -ge $stop; $k--) {
		$word += $Puzzle[$Row][$k]
	}	
	$SEARCH_WORD -eq $word
}

function Look-Down {
	param([char[][]]$Puzzle, $Row, $Col)
	
	$word = ''
	$stop = $Row + $SEARCH_WORD.Length - 1
	for($k = $Row; $k -le $stop; $k++) {
		$word += $Puzzle[$k][$Col]
	}
	
	$SEARCH_WORD -eq $word
}

function Look-Up {
	param([char[][]]$Puzzle, $Row, $Col)
	
	$word = ''
	$stop = $Row - $SEARCH_WORD.Length + 1
	for($k = $Row; $k -ge $stop; $k--) {
		$word += $Puzzle[$k][$Col]
	}
	
	$SEARCH_WORD -eq $word
}

function Look-RightDiagonal {
	param([char[][]]$Puzzle, $Row, $Col, [switch]$Down)
	
	$ret = $false
	if($Down) {
		$stop = $Row + $SEARCH_WORD.Length - 1
		$r = $Row
		$c = $Col
		$word = ''
		while($r -le $stop) {
			$word += $Puzzle[$r][$c]
			$r++
			$c++
		}
		$ret = $word -eq $SEARCH_WORD
	} else {
		$stop = $Row - $SEARCH_WORD.Length + 1
		$r = $Row
		$c = $Col
		$word = ''
		while($r -ge $stop) {
			$word += $Puzzle[$r][$c]
			$r--
			$c++
		}
		$ret = $word -eq $SEARCH_WORD
	}
	
	$ret
}

function Look-LeftDiagonal {
	param([char[][]]$Puzzle, $Row, $Col, [switch]$Down)
	
	$ret = $false
	if($Down) {
		$stop = $Row + $SEARCH_WORD.Length - 1
		$r = $Row
		$c = $Col
		$word = ''
		while($r -le $stop) {
			$word += $Puzzle[$r][$c]
			$r++
			$c--
		}
		$ret = $word -eq $SEARCH_WORD
	}
	else {
		$stop = $Row - $SEARCH_WORD.Length + 1
		$r = $Row
		$c = $Col
		$word = ''
		while($r -ge $stop) {
			$word += $Puzzle[$r][$c]
			$r--
			$c--
		}
		$ret = $word -eq $SEARCH_WORD
	}
	
	$ret
}

function Do-Part1 {
	param([char[][]]$Puzzle)
	
	$foundXY = @{F=@();B=@();U=@();D=@();UF=@();DF=@();UB=@();DB=@()}
	$numRows = $Puzzle.Count
	$numCols = $Puzzle[0].Count
	
	for($i = 0; $i -lt $numRows; $i++) {
		for($j = 0; $j -lt $numCols; $j++) {
			# Check only if it starts with X.
			if($Puzzle[$i][$j] -eq 'X') {
				$xy = "$i,$j"
				# Check forward
				$canLookForward = $j -le ($numCols - $SEARCH_WORD.Length)
				if($canLookForward) {
					$stop = $j + $SEARCH_WORD.Length - 1
					if($SEARCH_WORD -eq ($Puzzle[$i][$j..$stop] -join '')) {
						$foundXY.F += $xy
					}
				}
				# Check backward
				$canLookBackward = $j -ge $SEARCH_WORD.Length - 1
				if($canLookBackward) {
					if(Look-Backward $Puzzle $i $j) {
						$foundXY.B += $xy
					}
				}
				# Check up
				$canLookUp = $i -ge $SEARCH_WORD.Length - 1
				if($canLookUp) {
					if(Look-Up $Puzzle $i $j) {
						$foundXY.U += $xy
					}
				}
				# Check down
				$canLookDown = $i -le ($numRows - $SEARCH_WORD.Length)
				if($canLookDown) {
					if(Look-Down $Puzzle $i $j) {
						$foundXY.D += $xy
					}
				}
				# Check diagonals
				if($canLookUp -and $canLookForward) {
					if(Look-RightDiagonal $Puzzle $i $j) {
						$foundXY.UF += $xy
					}
				}
				if($canLookDown -and $canLookForward) {
					if(Look-RightDiagonal $Puzzle $i $j -Down) {
						$foundXY.DF += $xy
					}
				}
				if($canLookUp -and $canLookBackward) {
					if(Look-LeftDiagonal $Puzzle $i $j) {
						$foundXY.UB += $xy
					}
				}
				if($canLookDown -and $canLookBackward) {
					if(Look-LeftDiagonal $Puzzle $i $j -Down) {
						$foundXY.DB += $xy
					}
				}
			}
		}
	}
	$count = 0
	$foundXY.Keys | ForEach-Object {
		$count += $foundXY[$_].Count
	}
	@{Count=$count;XY=$foundXY}
}

function Do-Part2 {
	param([char[][]]$Puzzle)
	
	# M.S	S.S		M.M		S.M
	# .A.	.A.		.A.		.A.
	# M.S	M.M		S.S		S.M
	# Start upper left corner clockwise
	$validMAS = @(
		'MSSM',
		'SSMM',
		'MMSS',
		'SMMS'
	)
	$corners = @(
		(-1, -1),
		(-1, 1),
		(1, 1),
		(1, -1)
	)
	$numRows = $Puzzle.Count
	$numCols = $Puzzle[0].Count
	# Look for A's not on the edge.
	$rowStart = ($SEARCH_WORD.Length / 2) - 1
	$rowEnd = $numRows - ($SEARCH_WORD.Length / 2)
	$colStart = ($SEARCH_WORD.Length / 2) - 1
	$colEnd = $numCols - ($SEARCH_WORD.Length / 2)
	$found = 0
	for($i = $rowStart; $i -le $rowEnd; $i++) {
		for($j = $colStart; $j -le $colEnd; $j++) {
			if($Puzzle[$i][$j] -eq 'A') {
				$word = ''
				foreach($corner in $corners) {
					$ii = $i + $corner[0]
					$jj = $j + $corner[1]
					$word += $Puzzle[$ii][$jj]
				}
				if($word -in $validMAS) {
					$found++
				}
			}
		}
	}
	
	Write-Host "Found $found X-MAS's"
}

#--------------------------
$lines = Get-Content $InputFile

$puzzle = [char[][]]::new($lines.Count, $lines[0].Length)

for($i = 0; $i -lt $puzzle.Count; $i++) {
	$puzzle[$i] = $lines[$i].ToCharArray()
}

Do-Part1 $Puzzle

Do-Part2 $Puzzle












