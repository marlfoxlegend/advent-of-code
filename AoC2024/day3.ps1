param($InputFile, [switch]$Display)


$sum1 = 0
$sum2 = 0
$lineNum = 0
Get-Content $InputFile -Raw | ForEach-Object {
	$line = $_
	$lineNum++
	if($Display) { Write-Host "Line #$lineNum" }
	$found = [regex]::Matches($line, 'mul\(\d+,\d+\)') | Sort-Object Index
	$foundDoDont = @{Do=@();Dont=@()}
	[regex]::Matches($line, "do[n't]*\(\)") | Sort-Object Index |
		ForEach-Object {
			if($_.Value -eq 'do()') { $foundDoDont.Do += [long]$_.Index }
			else { $foundDoDont.Dont += [long]$_.Index }
		}
	$invalidRanges = @()
	$j = 0
	foreach($dont in $foundDoDont.Dont) {
		while($j -lt $foundDoDont.Do.Count) {
			$do = $foundDoDont.Do[$j]
			if($dont -lt $do) {
				if($invalidRanges.Count -eq 0) {
					$invalidRanges += ,@($dont, $do)
				}
				elseif($invalidRanges[-1][1] -ne $do) {
					$invalidRanges += ,@($dont, $do)
				}
				break
			}
			$j++
		}
		# Dont index is past all Do indexes.
		if($j -eq $foundDoDont.Do.Count -and $dont -gt $foundDoDont.Do[-1]) {
			#[void] $invalidRanges.Add( @($dont, $line.Length) )
			$invalidRanges += ,@($dont, $line.Length)
			break
		}
	}

	foreach($match in $found) {
		$inBadRange = $false
		foreach($rng in $invalidRanges) {
			$inBadRange = ($match.Index -ge $rng[0]) -and ($match.Index -le $rng[1])
			if($inBadRange) { break }
		}
		if($Display) {
			Write-Host "  $($match.Index)" -ForegroundColor DarkCyan -NoNewLine
			Write-Host " not in: " -NoNewLine
			foreach($rng in $invalidRanges) {
				Write-Host "[$($rng[0]), $($rng[1])] " -ForegroundColor DarkYellow -NoNewLine
			}
			$color = -not $inBadRange ? [System.ConsoleColor]::Green : [System.ConsoleColor]::Red
			Write-Host " $(-not $inBadRange)" -ForegroundColor $color
		}
		$numbers = [regex]::Match($match, '\d+,\d+').Value
		$n1, $n2 = [long[]]($numbers -split ',')
		if(-not $inBadRange) { $sum2 += $n1 * $n2 }
		$sum1 += $n1 * $n2
	}
}

Write-Host "Sum of products: $sum1"
Write-Host "Sum of valid products: $sum2"