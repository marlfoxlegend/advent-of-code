param($InputFile, $NumRobots = 2)

$numpadMap = @{
	'A' = 2,3
	0 = 1,3
	1 = 0,2
	2 = 1,2
	3 = 2,2
	4 = 0,1
	5 = 1,1
	6 = 2,1
	7 = 0,0
	8 = 1,0
	9 = 2,0
}

$arrowpadMap = @{
	'A' = 2,0
	'^' = 1,0
	'<' = 0,1
	'v' = 1,1
	'>' = 2,1
}

function Traverse-NumberPad {
    param($numpad, $code)
	
	$results = [ordered]@{}
	$code = 'A' + $code
	for($i = 0; $i -lt $code.Length - 1; $i++) {
		$startKey = [char]::IsNumber($code[$i]) ? [int]::Parse($code[$i]) : [string]$code[$i]
		$endKey = [char]::IsNumber($code[$i+1]) ? [int]::Parse($code[$i+1]) : [string]$code[$i+1]
		$result = Find-AllPaths $numpad $numpadMap[$startKey] $numpadMap[$endKey]
		$paths = foreach($res in $result) {
			,@("${res}A")
		}
		$results["$startKey $endKey"] = $paths
	}
	
	$results
}

function Traverse-ArrowPad {
	param($arrowpad, $path)
	
	if($null -eq $path) {
		Write-Host "null path"
		return
	}
	$results = [ordered]@{}
	$path = "A$path"
	for($i = 0; $i -lt $path.Length - 1; $i++) {
		$startKey = [string]$path[$i]
		$endKey = [string]$path[$i+1]
		$result = Find-AllPaths $arrowpad $arrowpadMap[$startKey] $arrowpadMap[$endKey]
		$robotPaths = foreach($res in $result) {
			,@("${res}A")
		}
		$results["$i $startKey $endKey"] = $robotPaths
	}
	$results
}

function Find-AllPaths {
	param($pad, $startPos, $endPos)
	
	$result = [System.Collections.Generic.List[string[]]]::new()
	$path = [System.Collections.Generic.List[string]]::new()
	$variance = @{}
	$maxLen = [System.Math]::Abs($endPos[0] - $startPos[0]) + [System.Math]::Abs($endPos[1] - $startPos[1])
	Create-Path $pad $endPos "$startPos x" $path $maxLen @{} $result $variance
	$result
}

$script:MinVariance = [int]::MaxValue

function Create-Path {
    param($pad, [int[]]$endPos, [string]$current, $path, $maxLen, $visited, $result)
	
	if($path.Count -gt $maxLen) { return }
	$currentParts = $current -split ' '
	$x = [int]$currentParts[0]
	$y = [int]$currentParts[1]
	if($endPos[0] -eq $x -and $endPos[1] -eq $y) {
		$newPath = ($path -join '')
		$result.Add($newPath)
		return
	}
	
	$visited["$x $y"] = $true
	foreach($neighbor in @( @(1,0,'>'), @(-1,0,'<'), @(0,1,'v'), @(0,-1,'^') )) {
		$dx = [int]$neighbor[0] + $x
		$dy = [int]$neighbor[1] + $y
		$dir = $neighbor[2]
		if(($dx -lt 0 -or $dx -ge $pad[0].Count) -or ($dy -lt 0 -or $dy -ge $pad.Count) -or $pad[$dy][$dx] -eq '/') { continue }
		if(-not $visited["$dx $dy"]) {
			$path.Add("$dir")
			Create-Path $pad $endPos "$dx $dy $dir" $path $maxLen $visited $result
			$path.RemoveAt($path.Count - 1)
		}
	}
	$visited["$x $y"] = $false

}

function Combine-Paths {
	param($possiblePaths)
	
	$combined = @('')
	foreach($key in $possiblePaths.Keys) {
		$path = $possiblePaths[$key]
		$combined = foreach($acc in $combined) {
			foreach($item in $path) {
				$acc + $item
			}
		}
	}
	$combined | Sort-Object -Property Length
}

function Expand-Paths {
    param($arrowpad, $paths)
    
    $results = foreach($path in $paths) {
        $possiblePaths = Traverse-ArrowPad $arrowpad $path
		Combine-Paths $possiblePaths
    }
    $minLen = ($results | Measure-Object -Property Length -Minimum).Minimum
    $results | Where-Object { $_.Length -eq $minLen }
}

function Get-Variance {
    param([string]$s)
    
    $switches = 0
    for($i = 0; $i -lt $s.Length - 1; $i++) {
        if($s[$i] -ne $s[$i+1]) { $switches++ }
    }
    $switches
}

#----------------------------------
# Number Pad
# +---+---+---+
# | 7 | 8 | 9 |
# +---+---+---+
# | 4 | 5 | 6 |
# +---+---+---+
# | 1 | 2 | 3 |
# +---+---+---+
#     | 0 | A |
#     +---+---+
# Arrow Pad
#     +---+---+
#     | ^ | A |
# +---+---+---+
# | < | v | > |
# +---+---+---+

$codes = Get-Content $InputFile
$numpad = [string[][]]::new(4, 3)
$arrowpad = [string[][]]::new(2, 3)
$np = 0
foreach($strip in '7,8,9','4,5,6','1,2,3',"/,0,A") {
	$numpad[$np] = $strip -split ','
	$np++
}
$ap = 0
foreach($strip in '/,^,A','<,v,>') {
	$arrowpad[$ap] = $strip -split ','
	$ap++
}

$complexity = 0
foreach($code in $codes) {
	$possiblePaths = Traverse-NumberPad $numpad $code
	$paths = Combine-Paths $possiblePaths
	$robots = 0
	while($robots -lt $NumRobots) {
		$paths = Expand-Paths $arrowpad $paths
		$robots++
	}
	
	$pathLen = $paths[0].Length
	$codeNum = [int]::Parse($code.SubString(0, $code.IndexOf('A')))
	$subtotal = $pathLen * $codeNum
	$complexity += $subtotal
	Write-Host "$pathLen * $codeNum = $subtotal"
}

$complexity









