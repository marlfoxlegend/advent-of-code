$script:callCount = 0

function Count-Devices2-Debug {
    param($Nodes, $Key, $Seen, $FFT, $DAC, $Visited)
    
    $script:callCount++
    if($script:callCount % 10000 -eq 0) {
        Write-Host "Call count: $script:callCount, Current key: $Key, Path: $($Visited.Keys -join '->')"
    }
    
    # Safety check - if we've made too many calls, something is wrong
    if($script:callCount -gt 100000) {
        Write-Host "ABORT: Too many recursive calls!"
        return $Seen
    }
    
    if($Visited.ContainsKey($Key)) {
        return $Seen
    }
    
    # Check if key exists in graph
    if(-not $Nodes.ContainsKey($Key)) {
        Write-Host "WARNING: Key '$Key' not found in graph!"
        return $Seen
    }
    
    # Base Case
    if($Nodes[$Key].Count -eq 1 -and $Nodes[$Key][0] -eq 'out') {
        if($FFT -ge 1 -and $DAC -ge 1) {
            return $Seen + 1
        }
        return $Seen
    }
    
    $Visited[$Key] = $true
    
    foreach($device in $Nodes[$Key]) {
        $newFFT = $FFT
        $newDAC = $DAC
        $newVisited = $Visited.Clone()
        
        if($device -eq 'fft') { $newFFT++ }
        if($device -eq 'dac') { $newDAC++ }
        
        $Seen = Count-Devices2-Debug $Nodes $device $Seen $newFFT $newDAC $newVisited
    }
    
    return $Seen
}

$part2 = Count-Devices2-Debug $devices 'svr' 0 0 0 @{}