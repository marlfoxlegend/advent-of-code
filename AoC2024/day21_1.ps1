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


function Traverse-ArrowPad {
	param($dirToDirCost, $dirToDirMap, [int]$repeat)

	while($repeat -gt 0) {
		$newCosts = @{}
		foreach($dirToDir in $dirToDirMap.Keys) {
			$best = [long]::MaxValue
			# A< --> Av<<A, A<v<A for each path split and add costs from last depth.
			foreach($path in $dirToDirMap[$dirToDir]) {
				$fullPath = 'A' + $path
				$cost = 0
				for($i = 0; $i -lt $fullPath.Length - 1; $i++) {
					$fromKey = [string]$fullPath[$i]
					$toKey = [string]$fullPath[$i+1]
					$cost += $dirToDirCost["$fromKey$toKey"]
				}

				if($cost -lt $best) {
					$best = $cost
				}
			}
			$newCosts[$dirToDir] = $best
		}
		foreach($k in $newCosts.Keys) { $dirToDirCost[$k] = $newCosts[$k] }
		$repeat--
	}
}

function Find-AllPaths {
	param($pad, $startPos, $endPos)

	$result = [System.Collections.Generic.List[string]]::new()
	$path = [System.Collections.Generic.List[string]]::new()
	if($null -eq $endPos) {Write-Host 'Bad endPos.'; return}
	$maxLen = [System.Math]::Abs($endPos[0] - $startPos[0]) + [System.Math]::Abs($endPos[1] - $startPos[1])
	Create-Path $pad $endPos "$startPos x" $path $maxLen @{} $result
	$result
}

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

#-------------------------------------------------------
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

$arrowKeys = @($arrowpadMap.Keys)
$dirToDirMap = @{}
foreach($key in $arrowKeys) {
	foreach($k in $arrowKeys) {
		$result = Find-AllPaths $arrowpad $arrowpadMap[$key] $arrowpadMap[$k]
		$dirToDirMap["$key$k"] = foreach($res in $result) {
			,@("${res}A")
		}
	}
}


$complexity = 0
foreach($code in $codes) {
	$dirToDirCost = @{}
	foreach($key in $dirToDirMap.Keys) {
		$dirToDirCost[$key] = 1 #($dirToDirMap[$key] | Measure-Object { $_.Length } -Minimum).Minimum
	}

	Traverse-ArrowPad $dirToDirCost $dirToDirMap $NumRobots

	$fullCode = 'A' + $code
	$pathLen = 0
	for($i = 0; $i -lt $fullCode.Length - 1; $i++) {
		$startKey = [char]::IsNumber($fullCode[$i]) ? [int]::Parse($fullCode[$i]) : [string]$fullCode[$i]
		$endKey   = [char]::IsNumber($fullCode[$i+1]) ? [int]::Parse($fullCode[$i+1]) : [string]$fullCode[$i+1]

		$paths = [string[]]@(Find-AllPaths $numpad $numpadMap[$startKey] $numpadMap[$endKey])
		#Write-Host $paths.GetType().FullName, "$paths", $paths.Count
		#if($paths -is [System.Object[]]) {
		#	foreach($p in $paths) {
		#		Write-Host "$p"
		#	}
		#}
		$best = [long]::MaxValue
		foreach($p in $paths) {
			$fullPath = 'A' + $p + 'A'
			$cost = 0
			for($j = 0; $j -lt $fullPath.Length - 1; $j++) {
				$from = [string]$fullPath[$j]
				$to = [string]$fullPath[$j+1]
				$cost += $dirToDirCost["$from$to"]
			}
			if ($cost -lt $best) { $best = $cost }
		}
		$pathLen += $best
	}
	$codeNum = [int]::Parse($code.SubString(0, $code.IndexOf('A')))
	Write-Host "$pathLen * $codeNum"
	$complexity += $pathLen * $codeNum
}

$complexity














