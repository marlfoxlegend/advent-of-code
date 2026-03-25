param([Parameter(Mandatory)]$InputFile)





#----------------------------------------
$lists = Get-Content $InputFile | ForEach-Object {
	$locations = ($_ -split '\s+')
	[pscustomobject]@{
		Left = [long]$locations[0]
		Right = [long]$locations[1]
	}
}

$llist = $lists.Left | Sort-Object

$rlist = $lists.Right | Sort-Object

$distances = [long]0
for($i = 0; $i -lt $llist.Count; $i++) {
	$distances += [Math]::Abs($llist[$i] - $rlist[$i])
}
"Total distances: $distances"

$llist = $llist | Select-Object -Unique
$similarity = 0
foreach($loc in $llist) {
	$similarity += ($rlist -eq $loc).Count * $loc
}
"Similarity score: $similarity"