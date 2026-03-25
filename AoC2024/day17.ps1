param($InputFile, [switch]$Part1)

$REGS = @{
	4 = 0
	5 = 0
	6 = 0
}

$script:iptr = 0
$script:output = @()

function adv {
	param([int]$combo)
	
	$num = $REGS[4]
	$val = $combo -in $REGS.Keys ? $REGS[$combo] : $combo
	$div = [System.Math]::Pow(2, $val)
	$REGS[4] = [System.Math]::Truncate($num / $div)

	return 2
}

function bxl {
	param([int]$literal)
	$REGS[5] = $REGS[5] -bxor $literal
	
	return 2
}

function bst {
	param([int]$combo)
	
	$val = $combo -in $REGS.Keys ? $REGS[$combo] : $combo
	$REGS[5] = $val % 8
	
	return 2
}

function jnz {
	param([int]$literal)
	
	if($REGS[4] -eq 0) { return 2 }
	$script:iptr = $literal
	
	return 0
}

function bxc {
	param($ignored)
	
	$REGS[5] = $REGS[5] -bxor $REGS[6]
	
	return 2
}

function out {
	param([int]$combo)
	
	$val = $combo -in $REGS.Keys ? $REGS[$combo] : $combo
	$script:output += "$($val % 8)"
	
	return 2
}

function bdv {
	param([int]$combo)

	$num = $REGS[4]
	$val = $combo -in $REGS.Keys ? $REGS[$combo] : $combo
	$div = [System.Math]::Pow(2, $val)
	
	$REGS[5] = [System.Math]::Truncate($num / $div)
	
	return 2
}

function cdv {
	param([int]$combo)

	$num = $REGS[4]
	$val = $combo -in $REGS.Keys ? $REGS[$combo] : $combo
	$div = [System.Math]::Pow(2, $val)
	
	$REGS[6] = [System.Math]::Truncate($num / $div)
	
	return 2
}

#----------------------------------
$lines = Get-Content $InputFile
$program = $null
$startA = 0
$startB = 0
$startC = 0
foreach($line in $lines) {
	if($line -like 'Register*') {
		$num = [int]($line -split ': ')[1]
		if($line -like '*A*') { $startA = $num }
		elseif($line -like '*B*') { $startB = $num }
		else { $startC = $num }
	}
	elseif($line -ne '') {
		$program = (($line -split ': ')[1]) -split ','
	}
}

$validA = $Part1 ? ($startA - 1) : 35184372088832
$goal = "$program"
$counter = 0
while($script:iptr -le $program.Count - 1) {
	$opcode = [int]$program[$script:iptr]
	$operand = [int]$program[$script:iptr + 1]
	
	$ret = switch($opcode) {
		0 { adv $operand; break }
		1 { bxl $operand; break }
		2 { bst $operand; break }
		3 { jnz $operand; break }
		4 { bxc $operand; break }
		5 { out $operand; break }
		6 { bdv $operand; break }
		7 { cdv $operand; break }
	}
	
	if($opcode -eq 3 -and $program[$script:iptr] -ne $script:output[-1]) { break }
	$script:iptr += $ret
}
if($Part1) {
	Write-Host ($script:output -join ',')
	return
}
function Run-Program {
    param([long]$a)
    $regs = @{ 4 = $a; 5 = 0; 6 = 0 }
    $iptr = 0
    $out = @()
    while ($iptr -le $program.Count - 1) {
        $opcode = [int]$program[$iptr]
        $operand = [int]$program[$iptr + 1]
        switch ($opcode) {
            0 { $v = $operand -in $regs.Keys ? $regs[$operand] : $operand; $regs[4] = [Math]::Truncate($regs[4] / [Math]::Pow(2, $v)); $iptr += 2 }
            1 { $regs[5] = $regs[5] -bxor $operand; $iptr += 2 }
            2 { $v = $operand -in $regs.Keys ? $regs[$operand] : $operand; $regs[5] = $v % 8; $iptr += 2 }
            3 { if ($regs[4] -ne 0) { $iptr = $operand } else { $iptr += 2 } }
            4 { $regs[5] = $regs[5] -bxor $regs[6]; $iptr += 2 }
            5 { $v = $operand -in $regs.Keys ? $regs[$operand] : $operand; $out += $v % 8; $iptr += 2 }
            6 { $v = $operand -in $regs.Keys ? $regs[$operand] : $operand; $regs[5] = [Math]::Truncate($regs[4] / [Math]::Pow(2, $v)); $iptr += 2 }
            7 { $v = $operand -in $regs.Keys ? $regs[$operand] : $operand; $regs[6] = [Math]::Truncate($regs[4] / [Math]::Pow(2, $v)); $iptr += 2 }
        }
    }
    return $out
}

# Search digit by digit from the end
$candidates = [System.Collections.Generic.List[long]]@(0)
for ($i = $program.Count - 1; $i -ge 0; $i--) {
    $next = [System.Collections.Generic.List[long]]@()
    foreach ($c in $candidates) {
        for ($digit = 0; $digit -le 7; $digit++) {
            $a = ($c * 8) + $digit
            $result = Run-Program $a
            if ($result.Count -gt 0 -and $result[0] -eq [int]$program[$i]) {
                $next.Add($a)
            }
        }
    }
    $candidates = $next
}

Write-Host "Answer: $($candidates | Sort-Object | Select-Object -First 1)"


















