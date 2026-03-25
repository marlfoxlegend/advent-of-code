class Rational {
    [long]$Numerator
    [long]$Denominator
    
    Rational([long]$num, [long]$den = 1) {
		if($den -eq 0) { throw [System.InvalidOperationException]::new("Denominator can not be 0") }
        $gcd = [Rational]::GCD($num, $den)
        $this.Numerator = $num / $gcd
        $this.Denominator = $den / $gcd
    }
    
    static [long] GCD([long]$a, [long]$b) {
        $a = [Math]::Abs($a)
        $b = [Math]::Abs($b)
        while ($b -ne 0) {
            $temp = $b
            $b = $a % $b
            $a = $temp
        }
        return $a
    }
	
	static [Rational] Zero() {
		return [Rational]::new(0,1)
	}
	
	static [Rational[]] Standardize([Rational]$r1, [Rational]$r2) {
		$r1Num = $r1.Numerator * $r2.Denominator
		$r2Num = $r2.Numerator * $r1.Denominator
		$den = $r1.Denominator * $r2.Denominator
		$r1.Numerator = $r1Num
		$r1.Denominator = $den
		$r2.Numerator = $r2Num
		$r2.Denominator = $den
		
		return @($r1, $r2)
    }
	
    [Rational] Subtract([Rational]$other) {
        $num = $this.Numerator * $other.Denominator - $other.Numerator * $this.Denominator
        $den = $this.Denominator * $other.Denominator
        return [Rational]::new($num, $den)
    }
	
	[Rational] Add([Rational]$other) {
        $num = $this.Numerator * $other.Denominator + $other.Numerator * $this.Denominator
        $den = $this.Denominator * $other.Denominator
        return [Rational]::new($num, $den)
    }
    [Rational] Multiply([Rational]$other) {
        return [Rational]::new($this.Numerator * $other.Numerator, 
                               $this.Denominator * $other.Denominator)
    }
    
    [Rational] Divide([Rational]$other) {
        return [Rational]::new($this.Numerator * $other.Denominator, 
                               $this.Denominator * $other.Numerator)
    }
	
	[bool] GreaterThan([Rational]$other) {
		$r = [Rational]::Standardize($this, $other)
		return $r[0].Numerator -gt $r[1].Numerator
	}
	
	[bool] GreaterThanOrEqual([Rational]$other) {
		return $this.Equals($other) -or $this.GreaterThan($other)
	}
	
	[bool] LessThan([Rational]$other) {
		$r = [Rational]::Standardize($this, $other)
		return $r[0].Numerator -lt $r[1].Numerator
	}
	
	[bool] LessThanOrEqual([Rational]$other) {
		return $this.Equals($other) -or $this.LessThan($other)
	}
	
    [string] ToString() {
        if ($this.Denominator -eq 1) { return $this.Numerator.ToString() }
        return "$($this.Numerator)/$($this.Denominator)"
    }
    
    [double] ToDouble() {
        return [double]$this.Numerator / [double]$this.Denominator
    }
	
    [long] ToLong() {
        return [long]$this.Numerator / [long]$this.Denominator
    }
	
	[bool] Equals([Rational]$other) {
		return $this.Numerator * $other.Denominator -eq $other.Numerator * $this.Denominator
	}
}
