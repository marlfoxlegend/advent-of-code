param($InputFile, $Part, $MaxPasses = 25)


function Arrange-Stones {
	param($stones, $passes)
	
	if($passes -ge $MaxPasses) {
		$stones
		return
	}
	
	$newStones = @{}
	# Check all stones and apply rules
	foreach($key in @($stones.Keys)) {
		$count = $stones[$key]
		$stone = [bigint]::Parse($key)
		if($stone -eq 0) {
			$newStones['1'] = ($newStones['1'] ?? 0) + $count
		}
		elseif($key.Length % 2 -eq 0) {
			$newSize = $key.Length / 2
			$leftStone = $key.Substring(0, $newSize)
			$rightStone = "$([bigint]($key.Substring($newSize)))"
			
			$newStones[$leftStone] = ($newStones[$leftStone] ?? 0) + $count
			$newStones[$rightStone] = ($newStones[$rightStone] ?? 0) + $count
		} else {
			$newKey = "$($stone * 2024)"
			$newStones[$newKey] = ($newStones[$newKey] ?? 0) + $count
		}
	}
	#Merge-Stones $stones $newStones
	#Remove-ZeroStones $stones
	Arrange-Stones $newStones ($passes + 1)
}

function Merge-Stones {
	param([hashtable]$stones, [hashtable]$newStones)
	
	foreach($key in $newStones.Keys) {
		if($stones.ContainsKey($key)) {
			$stones[$key] += $newStones[$key]
		} else {
			$stones[$key] = $newStones[$key]
		}
	}
}

function Remove-ZeroStones {
	param([hashtable]$stones)
	
	$badKeys = $stones.Keys | Where-Object { $stones[$_] -eq 0 }
	foreach($key in $badKeys) {
		$stones.Remove($key)
	}
}

#-------------------------------
$stones = @{}
(Get-Content $InputFile -Raw) -split ' ' | ForEach-Object {
	$stones["$_"] = 1
}

Arrange-Stones $stones 0















