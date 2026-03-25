# Button Combinations Calculator - Input File Version
# Takes an input file and processes machine configurations

param(
    [Parameter(Mandatory=$true)]
    [string]$InputFile
)

function Apply-Button {
    <#
    .SYNOPSIS
    Press a button and see what happens to the state.
    
    .PARAMETER State
    Current state (array of 0s and 1s)
    
    .PARAMETER Button
    Array of indices to toggle
    #>
    param(
        [int[]]$State,
        [int[]]$Button
    )
    
    $newState = $State.Clone()
    foreach ($index in $Button) {
        $newState[$index] = 1 - $newState[$index]  # Flip the bit
    }
    return $newState
}

function Press-Buttons {
    <#
    .SYNOPSIS
    Press a combination of buttons and see the final state.
    
    .PARAMETER Buttons
    Array of button definitions (each is an array of indices)
    
    .PARAMETER WhichToPress
    Array of 0s and 1s indicating which buttons to press
    
    .PARAMETER NumBits
    Number of bits in the state
    #>
    param(
        [System.Collections.ArrayList]$Buttons,
        [int[]]$WhichToPress,
        [int]$NumBits
    )
    
    $state = @(0) * $NumBits
    
    for ($i = 0; $i -lt $WhichToPress.Count; $i++) {
        if ($WhichToPress[$i] -eq 1) {
            $state = Apply-Button -State $state -Button $Buttons[$i]
        }
    }
    
    return $state
}

function Test-ArrayEqual {
    <#
    .SYNOPSIS
    Check if two arrays are equal
    #>
    param(
        [int[]]$Array1,
        [int[]]$Array2
    )
    
    if ($Array1.Count -ne $Array2.Count) {
        return $false
    }
    
    for ($i = 0; $i -lt $Array1.Count; $i++) {
        if ($Array1[$i] -ne $Array2[$i]) {
            return $false
        }
    }
    
    return $true
}

function Find-AllCombinations {
    <#
    .SYNOPSIS
    Try ALL possible button combinations and see which ones work.
    
    .PARAMETER Buttons
    Array of button definitions (each is an array of indices)
    
    .PARAMETER DesiredState
    The state we want to reach (array of 0s and 1s)
    
    .OUTPUTS
    Array of all working combinations
    #>
    param(
        [System.Collections.ArrayList]$Buttons,
        [int[]]$DesiredState
    )
    
    $numButtons = $Buttons.Count
    $numBits = $DesiredState.Count
    $workingCombinations = @()
    
    # Try all 2^n combinations
    # Use bit shift instead of Math.Pow to avoid floating point issues
    $totalCombinations = 1 -shl $numButtons
    
    for ($i = 0; $i -lt $totalCombinations; $i++) {
        # Convert number to binary representation of which buttons to press
        $whichToPress = @()
        for ($j = 0; $j -lt $numButtons; $j++) {
            $whichToPress += ($i -shr $j) -band 1
        }
        
        # See what state we get
        $finalState = Press-Buttons -Buttons $Buttons -WhichToPress $whichToPress -NumBits $numBits
        
        # Does it match what we want?
        if (Test-ArrayEqual -Array1 $finalState -Array2 $DesiredState) {
            $workingCombinations += ,@($whichToPress)
        }
    }
    
    return $workingCombinations
}

function Get-ButtonCombinations {
    <#
    .SYNOPSIS
    Calculate how many button combinations work and find the shortest path.
    
    .PARAMETER Buttons
    Array of button definitions (each is an array of indices)
    
    .PARAMETER DesiredState
    Target state (array of 0s and 1s)
    
    .OUTPUTS
    Hashtable with results
    #>
    param(
        [System.Collections.ArrayList]$Buttons,
        [int[]]$DesiredState
    )
    
    $numButtons = $Buttons.Count
    $numBits = $DesiredState.Count
    $totalCombinations = 1 -shl $numButtons
    
    $minPresses = $null
    $allSolutions = @()
    
    for ($i = 0; $i -lt $totalCombinations; $i++) {
        $whichToPress = @()
        for ($j = 0; $j -lt $numButtons; $j++) {
            $whichToPress += ($i -shr $j) -band 1
        }
        
        $finalState = Press-Buttons -Buttons $Buttons -WhichToPress $whichToPress -NumBits $numBits
        
        if (Test-ArrayEqual -Array1 $finalState -Array2 $DesiredState) {
            # Count button presses
            $numPresses = 0
            foreach ($val in $whichToPress) {
                if ($val -eq 1) { $numPresses++ }
            }
            
            # Track this solution
            $allSolutions += ,@($whichToPress)
            
            # Update minimum
            if ($minPresses -eq $null -or $numPresses -lt $minPresses) {
                $minPresses = $numPresses
            }
        }
    }
    
    # Find shortest solutions
    $shortestSolutions = @()
    if ($minPresses -ne $null) {
        foreach ($solution in $allSolutions) {
            $numPresses = 0
            foreach ($val in $solution) {
                if ($val -eq 1) { $numPresses++ }
            }
            if ($numPresses -eq $minPresses) {
                $shortestSolutions += ,@($solution)
            }
        }
    }
    
    return @{
        NumCombinations = $allSolutions.Count
        Solutions = $allSolutions
        IsSolvable = $allSolutions.Count -gt 0
        MinButtonPresses = $minPresses
        ShortestSolutions = $shortestSolutions
    }
}

function Format-Solution {
    <#
    .SYNOPSIS
    Pretty print which buttons to press.
    #>
    param(
        [int[]]$Solution
    )
    
    $pressed = @()
    for ($i = 0; $i -lt $Solution.Count; $i++) {
        if ($Solution[$i] -eq 1) {
            $pressed += $i
        }
    }
    
    if ($pressed.Count -gt 0) {
        return "Press buttons: $($pressed -join ', ')"
    } else {
        return "Don't press any buttons"
    }
}

# Main script execution
if (-not (Test-Path $InputFile)) {
    Write-Error "Input file not found: $InputFile"
    exit 1
}

# Parse the input file
$machines = Get-Content $InputFile | ForEach-Object {
    $s = ([regex]::Match($_, '\[([^\]]+)\]')).Groups[1].Value
    $Indicators = $s.ToCharArray() | ForEach-Object {
        $_ -eq '#'
    }
    $Buttons = [regex]::Matches($_, '\(([^)]+)\)') | ForEach-Object {
        , [int[]]($_.Groups[1].Value -split ',')
    }
    $Joltages = [int[]](([regex]::Match($_, '\{([^}]+)\}')).Groups[1].Value -split ',')
    [pscustomobject]@{Indicators=$Indicators;Buttons=$Buttons;Joltages=$Joltages}
}

Write-Host "Parsed $($machines.Count) machine(s) from input file"
Write-Host ""

# Process each machine
$machineNum = 0
$totalMinPresses = 0
foreach ($machine in $machines) {
    $machineNum++
    
    Write-Host "=" * 80
    Write-Host "Machine $machineNum"
    Write-Host "=" * 80
    
    # Convert indicators to desired state (True -> 1, False -> 0)
    $desiredState = $machine.Indicators | ForEach-Object { if ($_) { 1 } else { 0 } }
    
    # Convert buttons array to ArrayList
    $buttonsList = New-Object System.Collections.ArrayList
    foreach ($button in $machine.Buttons) {
        $buttonsList.Add($button) | Out-Null
    }
    
    Write-Host "Desired state: [$($desiredState -join ',')]"
    Write-Host "Buttons: $($machine.Buttons.Count) buttons"
    for ($i = 0; $i -lt $machine.Buttons.Count; $i++) {
        Write-Host "  Button $i`: toggles indices ($($machine.Buttons[$i] -join ','))"
    }
    Write-Host "Joltages: {$($machine.Joltages -join ',')}"
    Write-Host ""
    
    # Calculate button combinations
    $result = Get-ButtonCombinations -Buttons $buttonsList -DesiredState $desiredState
    
    Write-Host "Results:"
    Write-Host "  Total combinations: $($result.NumCombinations)"
    Write-Host "  Is solvable: $($result.IsSolvable)"
    
    if ($result.IsSolvable) {
        Write-Host "  Minimum button presses: $($result.MinButtonPresses)"
        $totalMinPresses += $result.MinButtonPresses
        Write-Host ""
        Write-Host "Shortest solution(s):"
        foreach ($solution in $result.ShortestSolutions) {
            $formatted = Format-Solution -Solution $solution
            Write-Host "  $formatted"
        }
    } else {
        Write-Host "  This configuration is IMPOSSIBLE to solve!"
    }
    
    Write-Host ""
}

Write-Host "=" * 80
Write-Host "Processing complete. Analyzed $machineNum machine(s)."
Write-Host "TOTAL MINIMUM BUTTON PRESSES: $totalMinPresses"
Write-Host "=" * 80
