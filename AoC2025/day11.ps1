param([Parameter(Mandatory)]$InputFile)



function Count-Devices {
	param($Nodes, $Key, $Seen)
	
	# Base Case
	if($Nodes[$Key].Count -eq 1 -and $Nodes[$Key][0] -eq 'out') {
		return $Seen + 1
	}
	
	foreach($device in $Nodes[$Key]) {
		$Seen = Count-Devices $Nodes $device $Seen
	}
	
	$Seen
}

function Count-Devices2 {
	param($Nodes, $Key, $FFT, $DAC, $Visited, $Memo)
	
	$cacheKey = "$Key|$FFT|$DAC"
	if($Memo.ContainsKey($cacheKey)) {
		return $Memo[$cacheKey]
	}

	# Cycle detection
	if($Visited.ContainsKey($Key)) {
		return 0
	}
	
	# Base Case
	if($Nodes[$Key].Count -eq 1 -and $Nodes[$Key][0] -eq 'out') {
		if($FFT -ge 1 -and $DAC -ge 1) {
			return 1
		}
		return 0
	}
	
	$Visited[$Key] = $true
	$totalPaths = 0
	foreach($device in $Nodes[$Key]) {
		$newFFT = $FFT
		$newDAC = $DAC
		$newVisited = $Visited.Clone()
		if($device -eq 'fft') { $newFFT = 1 }
		if($device -eq 'dac') { $newDAC = 1 }
		$totalPaths += Count-Devices2 $Nodes $device $newFFT $newDAC $newVisited $Memo
	}
	$Memo[$cacheKey] = $totalPaths
	$totalPaths
}

#-----------------------------------------
$devices = @{}
Get-Content $InputFile | ForEach-Object {
	$parentChild = ($_ -split ': ')
	$devices[$parentChild[0]] = @($parentChild[1] -split ' ')
}

$part1 = Count-Devices $devices 'you' 0
Write-Host "Part1 paths: $part1"
$memo = @{}
$part2 = Count-Devices2 $devices 'svr' 0 0 @{} $memo
Write-Host "Part2 paths: $part2"
