
# Function to find all paths from a starting node
function Get-AllPaths {
    param (
        [int]$node,
        [array]$currentPath = @()
    )
    
    $currentPath += $node
    
    $neighbors = $graph[$node]
    
    if ($neighbors.Count -eq 0) {
        # Dead end - return this path
        return ,@($currentPath)
    } else {
        $allPaths = @()
        foreach ($neighbor in $neighbors) {
            # Avoid cycles
            if ($currentPath -notcontains $neighbor) {
                $subPaths = Get-AllPaths -node $neighbor -currentPath $currentPath
                $allPaths += $subPaths
            }
        }
        return $allPaths
    }
}

# Collect all paths from all starting nodes
$allPaths = @()
foreach ($startNode in $allNodes) {
    $paths = Get-AllPaths -node $startNode
    $allPaths += $paths
}

# Find the longest path
$longestPath = $allPaths | Sort-Object -Property Length -Descending | Select-Object -First 1

Write-Host "Longest path (length $($longestPath.Length)):" -ForegroundColor Green
Write-Host ($longestPath -join ' -> ')

# Find missing nodes
$nodesInLongestPath = $longestPath
$missingNodes = $allNodes | Where-Object { $nodesInLongestPath -notcontains $_ }

Write-Host "`nMissing nodes:" -ForegroundColor Yellow
Write-Host ($missingNodes -join ', ')

# Try to insert missing nodes
Write-Host "`nAttempting to insert missing nodes..." -ForegroundColor Cyan

foreach ($missing in $missingNodes) {
    Write-Host "`nTrying to insert: $missing"
    
    # Check if missing node can come after any node in the path
    for ($i = 0; $i -lt $longestPath.Length; $i++) {
        $currentNode = $longestPath[$i]
        
        # Can current node connect to missing node?
        if ($graph[$currentNode] -contains $missing) {
            # Can missing node connect to the next node (if exists)?
            if ($i -eq $longestPath.Length - 1) {
                # At the end, just needs to connect
                Write-Host "  Can insert $missing after $currentNode (at end)" -ForegroundColor Green
            } else {
                $nextNode = $longestPath[$i + 1]
                if ($graph[$missing] -contains $nextNode) {
                    Write-Host "  Can insert $missing between $currentNode and $nextNode" -ForegroundColor Green
                }
            }
        }
    }
}