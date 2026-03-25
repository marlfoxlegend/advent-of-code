param($InputFile, [switch]$Test)

function Do-Part1 {
	param($Rules, $PagesList)
	
	$pageType = @{Sorted=@();Unsorted=@()}
	foreach($pages in $PagesList) {
		$breaksRule = $false
		for($i = 0; $i -lt $pages.Count; $i++) {
			$page = $pages[$i]
			$otherIndexes = $Rules[$page] | ForEach-Object {
				$index = $pages.IndexOf($_)
				if($index -ne -1) {
					$index
				}
			}
			if($otherIndexes.Count -eq 0) { continue }
			foreach($index in $otherIndexes) {
				if($pages.IndexOf($page) -gt $index) {
					$breaksRule = $true
					break
				}
			}
			if($breaksRule) { break }
		}
		if($breaksRule) {
			$pageType.Unsorted += ,$pages
		} else {
			$pageType.Sorted += ,$pages
		}
	}
	$sum = 0
	foreach($sort in $pageType.Sorted) {
		$mid = Get-MedianIndex $sort
		$sum += $sort[$mid]
	}
	
	@{
		Types = $pageType
		Sum = $sum
	}
}

function Get-MedianIndex {
	param($path)
	
	[Math]::Floor($path.Count / 2)
}

function Get-AllPaths {
    param (
        [int]$node,
        [System.Collections.Generic.HashSet[string]]$visitedPaths,
		$graph,
        [array]$currentPath = @()
    )
    
    $currentPath += $node
    
    # Get neighbors
    $neighbors = $graph[$node]
    
    if ($neighbors.Count -eq 0) {
        # Dead end - record the path
        return ,$currentPath
    } else {
        foreach ($neighbor in $neighbors) {
            $edge = "$node -> $neighbor"
            
            if (-not $visitedPaths.Contains($edge)) {
                $visitedPaths.Add($edge) | Out-Null
                Get-AllPaths -node $neighbor -visitedPaths $visitedPaths -graph $graph -currentPath $currentPath
            }
        }
    }
}

function Do-Part2 {
	param($Rules, $PagesList)
	
	$allPagesList = Do-Part1 $Rules $PagesList
	$unsorted = $allPagesList.Types.Unsorted
	$sum = 0
	foreach($list in $unsorted) {
		Write-Host "-----------------------------`n($list)`n" -ForegroundColor Yellow
		$graph = @{}
		foreach($page in $list) {
			$graph[$page] = @($Rules[$page] | Where-Object { $list.IndexOf($_) -ge 0 })
		}
		$paths = @()
		foreach($page in $list) {
			$visitedPaths = [System.Collections.Generic.HashSet[string]]::new()
			$paths += @(Get-AllPaths -node $page -visitedPaths $visitedPaths -graph $graph)
		}
		$path = $paths | Sort-Object Count -Descending | Select-Object -First 1
		$missingPages = $list | Where-Object { $_ -notin $path }
		Write-Host ('===Path: ' + ($path -join ' -> ') + '===')
		Write-Host "  Missing: ${missingPages}" -ForegroundColor Cyan
		foreach($missing in $missingPages) {
			$inserted = $false
			for($i = 0; $i -lt $path.Count; $i++) {
				$curNode = $path[$i]
				
				if($Rules[$curNode] -contains $missing) {
					if($i -eq $path.Count - 1) {
						$path = ,$path + @($missing)
						Write-Host "    $path ($missing added to end)" -ForegroundColor Green
						$inserted = $true
					} else {
						$nextNode = $path[$i+1]
						if($Rules[$missing] -contains $nextNode) {
							$index = $path.IndexOf($nextNode)
							$path = $path[0..($index - 1)] + @($missing) + $path[$index..($path.Count - 1)]
							Write-Host "    $path ($curNode -> $missing -> $nextNode)" -ForegroundColor DarkYellow
							$inserted = $true
						}
					}
				}
			}
			if(-not $inserted) {
				$path = @($missing) + $path
				Write-Host "    $path ($missing added to front)" -ForegroundColor DarkGreen
			}
		}
		
		$mid = Get-MedianIndex $path
		$sum += $path[$mid]
	}
	Write-Host "Unsorted sum: $sum"
	Write-Host " Total: $sum + $($allPagesList.Sum) = $($sum + $allPagesList.Sum)"
}

#---------------------------------
$rules = @{}
$pagesList = @()
Get-Content $InputFile | ForEach-Object {
	if($_ -like '*|*') {
		$x, $y = [int[]]@($_ -split '\|')
		if($null -eq $rules[$x]) { $rules[$x] = @($y) }
		else { $rules[$x] += $y }
	} else {
		$pages = [int[]]@($_ -split ',')
		$pagesList += ,$pages
	}
}

if($Test) {
	@{
		Lists = $pagesList
		Rules = $rules
	}
} else {
	 $part1 = Do-Part1 $rules $pagesList
	Write-Host "Part 1 Sum: $($part1.Sum)"

	Do-Part2 $rules $pagesList
}







