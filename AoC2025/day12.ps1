param([Parameter(Mandatory)]$ShapesFile, [Parameter(Mandatory)]$RegionsFile)



function Display-Matrix {
	param([long[][]]$Matrix, [switch]$AsBlocks)
	
	$strMatrix = "[`n"
	foreach($row in $Matrix) {
		$strRow = @($row | ForEach-Object {
			-not $AsBlocks ? $_ : $_ -eq 1 ? '#' : '.'
		})
		$strRow = ' [' + ($strRow -join ', ') + ']'
		$strMatrix += $strRow + "`n"
	}
	$strMatrix += ']'
	Write-Host $strMatrix
}


function Rotate-3x3Matrix {
	# Rotate a 3x3 matrix.
	param([long[][]]$Matrix, [long]$Rotations)

	$Rotations %= 4
	if($Rotations -eq 0) { $Matrix; return }
	if($Rotations -lt 0) { $Rotations = 4 + $Rotations }
	
	$result = $Matrix
	for($i = 0; $i -lt $Rotations; $i++) {
		$rotated = @()
		for($col = 0; $col -lt 3; $col++) {
			$newRow = @()
			for($row = 2; $row -ge 0; $row--) {
				$newRow += $result[$row][$col]
			}
			$rotated += ,@($newRow)
		}
		$result = $rotated
	}
	$result
}

function Solve-Presents {
	param($Shapes, $Regions)
	
	$goodRegions = @()
	foreach($region in $Regions) {
		$shapeArea = 0
		for($i = 0; $i -lt $region.Indexes.Count; $i++) {
			$shapeArea += $region.Indexes[$i] * ($Shapes[$i].Rows * $Shapes[$i].Cols)
		}
		if($shapeArea -le $region.Area) {
			$goodRegions += $region
		}
	}
	
	$goodRegions
}
#--------------------------------------
$shapes = @{}
$currentShape = $null
$matrix = @()

Get-Content $ShapesFile | ForEach-Object {
    if ($_ -match '^(\d+):$') {
        if ($null -ne $currentShape) {
            $shapes[$currentShape] = @{
                Index = $currentShape
                Rows = $matrix.Count
                Cols = $matrix[0].Count
                Matrix = [long[][]]$matrix
            }
        }
        $currentShape = [int]$matches[1]
        $matrix = @()
    }
    elseif ($_.Trim().Length -gt 0) {
        $row = @($_.ToCharArray() | ForEach-Object { if($_ -eq '#'){1}else{0} })
        $matrix += ,@($row)
    }
}

if ($null -ne $currentShape) {
    $shapes[$currentShape] = @{
        Index = $currentShape
        Rows = $matrix.Count
        Cols = $matrix[0].Count
        Matrix = [long[][]]$matrix
    }
}

$regions = Get-Content $RegionsFile | ForEach-Object {
	$area, $indexes = $_ -split ': '
	$area = [int[]]($area -split 'x')		# Width,Length
	@{
		W = $area[0]
		L = $area[1]
		Area = $area[0] * $area[1]
		Indexes = @($indexes -split ' ' | ForEach-Object { [int]$_ })
	}
}

Solve-Presents $shapes $regions
