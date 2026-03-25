function Get-GCD {
	param($a, $b, $c = $null)
	
	function Find-GCD {
		param($x, $y)
		
		if($x -eq 0) {
			$y
		} else {
			Find-GCD ($y % $x) $x
		}
	}
	
	if($null -eq $c) {
		Find-GCD $a $b
	} else {
		$bc = Find-GCD $b $c
		Find-GCD $a $bc
	}
}