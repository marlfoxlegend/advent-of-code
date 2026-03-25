param($InputFile, $Part)


function Merge-FilesAndSpaces {
	param($files, $spaces)
	
	$ptrFile = 1
	$ptrSpace = 0
	$ptrCur = $files.Count - 1
	$arr = [System.Collections.Generic.List[int]]::new($files.Count + $spaces.Count + 1)
	# Add first file indexes
	$val = @(0) * $files[0]
	$arr.AddRange([int[]]$val) | Out-Null
	while($ptrFile -le $ptrCur) {
		# Add end files to empty beginning spaces.
		
		if($spaces[$ptrSpace] -gt $files[$ptrCur]) {
			$val = @($ptrCur) * $files[$ptrCur]
			$arr.AddRange([int[]]$val) | Out-Null
			
			$spaces[$ptrSpace] -= $files[$ptrCur]
			$ptrCur--
		} else {
			$val = @($ptrCur) * $spaces[$ptrSpace]
			$arr.AddRange([int[]]$val) | Out-Null
			
			$files[$ptrCur] -= $spaces[$ptrSpace]
			$ptrSpace = [System.Math]::Min($ptrSpace + 1, $spaces.Count - 1)
			
			# Add next in line files.
			$val = @($ptrFile) * $files[$ptrFile]
			$arr.AddRange([int[]]$val) | Out-Null
			$ptrFile++
		}
	}
	
	$arr
}

function Merge-FilesAndSpaces2 {
	param($files, $spaces)

    # Build a list of segments: [type, id, size, position]
    # First, compute the starting position of each file and space
    $segments = [System.Collections.Generic.Dictionary[string, hashtable]]::new()
    $pos = 0
    for($i = 0; $i -lt $files.Count; $i++) {
        $segments.Add("file$i", @{ Type='file'; Id=$i; Size=$files[$i]; Pos=$pos })
        $pos += $files[$i]
        if($i -lt $spaces.Count) {
            $segments.Add("space$i$pos", @{ Type='space'; Id=$i; Size=$spaces[$i]; Pos=$pos })
            $pos += $spaces[$i]
        }
    }

    # Process files from highest ID to lowest
    for($fileId = $files.Count - 1; $fileId -ge 0; $fileId--) {
		if($fileId % 10 -eq 0) {
			Write-Host "$($files.Count - $fileId) / $($files.Count)"
		}
        # Find the file segment
        $fileSeg = $segments["file$fileId"]
        $fileSize = $fileSeg.Size

        # Find the leftmost free space segment that fits and is to the LEFT of this file
        $targetSpace = $null
        foreach($key in $segments.Keys) {
			$seg = $segments[$key]
            if($seg.Type -eq 'space' -and $seg.Size -ge $fileSize -and $seg.Pos -lt $fileSeg.Pos) {
                $targetSpace = $seg
                break
            }
        }
        if($null -eq $targetSpace) { continue }

        # Move the file: place it at targetSpace.Pos
        $oldPos = $fileSeg.Pos
        $fileSeg.Pos = $targetSpace.Pos

		$segments["space$($targetSpace.Id)"] = @{ Type='space'; Id=$targetSpace.Id; Size=$fileSize; Pos=$oldPos }

        # Shrink or remove the target space
        $targetSpace.Pos += $fileSize
        $targetSpace.Size -= $fileSize
		
    }

	Write-Host "Now calculating checksum..." -ForegroundColor Yellow
    # Now compute checksum from final positions
    $checksum = 0
    foreach($key in $segments.Keys) {
		$seg = $segments[$key]
        if($seg.Type -eq 'file' -and $seg.Size -gt 0) {
            for($i = 0; $i -lt $seg.Size; $i++) {
                $checksum += ($seg.Pos + $i) * $seg.Id
            }
        }
    }
    $checksum
}


function Add-FileIndex {
	param($index, $numRepeat, [System.Collections.Generic.List[int]]$list)
		
		while($numRepeat -gt 0) {
			$list.Add($index) | Out-Null
			$numRepeat--
		}
		$list
}

function Get-Checksum {
	param([int[]]$arr)
	
	$checksum = 0
	for($i = 0; $i -lt $arr.Count; $i++) {
		$checksum += $i * $arr[$i]
	}
	
	$checksum
}

#---------------------------------
$files = @()
$spaces = @()

$data = Get-Content $InputFile -Raw

$files = for($i = 0; $i -lt $data.Length; $i += 2) {
	[int]::Parse($data[$i])
}

$spaces = for($i = 1; $i -lt $data.Length; $i += 2) {
	[int]::Parse($data[$i])
}

if($Part -eq 2) {
	$chk = Merge-FilesAndSpaces2 $files $spaces
	Write-Host "Second checksum: $chk"
	return
}
$arr = Merge-FilesAndSpaces $files $spaces
Write-Host "First checksum: $(Get-Checksum $arr)"



