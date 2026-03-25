param($InputFile)


function Run-Part1 {
	param($available, $wanted)
	
	$numGoodDesigns = 0
	
	foreach($design in $wanted) {
		$numGoodDesigns += (Arrange-Towels $available $design 0 $design.Length @{}) -gt 0 ? 1 : 0
	}
	
	$numGoodDesigns
}

function Arrange-Towels {
	param($available, $design, $currentIndex, $remaining, $memo)
	
	if($remaining -le 0) { return 1 }
	
	if($memo.ContainsKey($currentIndex)) { return $memo[$currentIndex] }
	
	$ways = 0
	foreach($key in $available.Keys) {
		$towel = $available[$key]	
		$i = $design.IndexOf($towel, $currentIndex)
		
		if($i -eq $currentIndex) {
			$ways += Arrange-Towels $available $design ($currentIndex + $towel.Length) ($remaining - $towel.Length) $memo
		}
	}
	
	$memo[$currentIndex] = $ways
	return $ways
}

#-------------------------------
$available = @{}
$wanted = [System.Collections.Generic.List[string]]::new()
$lines = Get-Content $InputFile
$lines[0] -split ', ' | ForEach-Object {
	$available[$_] = $_
}

foreach($line in $lines) {
	if($line -eq '' -or $line.Contains(',')) { continue }
	[void]$wanted.Add($line)
}

$good = Run-Part1 $available $wanted
Write-Host $good




















