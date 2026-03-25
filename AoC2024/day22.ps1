param($InputFile, $Repeat)


function Create-Secret {
	param([ulong]$secret, $depth)
	
	$seed = $secret
	$secrets = for($i = 0; $i -lt $depth; $i++) {
		$secret = ((64 * $secret) -bxor $secret) % 16777216
		
		$secret = (($secret -shr 5) -bxor $secret) % 16777216
		
		$secret = (($secret * 2048) -bxor $secret) % 16777216

		$secret
	}
	
	@($seed) + $secrets
}

function Get-Prices {
	param($currentSecrets)

	$prices = [System.Collections.Generic.List[int[]]]::new()
	for($i = 0; $i -lt $currentSecrets.Count; $i++) {
		$price = $currentSecrets[$i] % 10
		if($i -eq 0) {
			[void]$prices.Add([int[]]($price, 0))
			continue
		}
		$lastPrice = $currentSecrets[$i - 1] % 10
		$diff = $price - $lastPrice
				
		[void]$prices.Add([int[]]($price, $diff))
	}
	
	$prices
}
#-------------------------------

$total = 0
$allPrices = @{}
$seeds = Get-Content $InputFile
foreach($seed in $seeds) {
	$secrets = Create-Secret $seed $Repeat
	$prices = Get-Prices $secrets
	$total += $secrets[-1]
	$allPrices[$seed] = @{}
	for($i = 4; $i -lt $prices.Count; $i++) {
		$diff1 = $prices[$i - 3][1]
		$diff2 = $prices[$i - 2][1]
		$diff3 = $prices[$i - 1][1]
		$diff4 = $prices[$i][1]
		
		$diffsKey = "$diff1 $diff2 $diff3 $diff4"
		if(-not $allPrices[$seed].ContainsKey($diffsKey)) {
			$allPrices[$seed][$diffsKey] = $prices[$i][0]
		}
	}
}
Write-Host $total

$bestDiffs = @{}
foreach($buyer in $allPrices.Keys) {
	foreach($diffs in $allPrices[$buyer].Keys) {
		$diffsKey = "$diffs"
		if (-not $bestDiffs.ContainsKey($diffsKey)) {
			$bestDiffs[$diffsKey] = 0
		}
		$bestDiffs[$diffsKey] += $allPrices[$buyer][$diffsKey]
	}
}

$finalBananas = ($bestDiffs.Values | Measure-Object -Maximum).Maximum
Write-Host "Bananas: $finalBananas"




















