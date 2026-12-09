# ==================================
# calculator.ps1
# Math helpers for ShellKit
# ==================================

<#
.SYNOPSIS
    Calculator and math helper commands.

.DESCRIPTION
    Invoke-Calculator intentionally supports only basic arithmetic:
    +, -, *, /, %, parentheses, power (^ or **), postfix factorial (!),
    pi/e constants, implicit multiplication, hex/binary literals, and
    numeric underscores.

    Trigonometric, logarithmic, square-root, power, rounding, and combinatorics
    helpers are separate commands with short aliases such as sin, log, sqrt,
    pow, C, P, gcd, and lcm.
#>

function Format-MathNumber {
    param([double]$Value)

    if ([double]::IsNaN($Value) -or [double]::IsInfinity($Value)) {
        return $Value
    }

    $rounded = [Math]::Round($Value, 12)
    if ([Math]::Abs($rounded) -lt 1e-12) {
        return 0
    }

    return $rounded
}

function Get-FactorialValue {
    param([double]$Value)

    if ($Value -lt 0 -or $Value -ne [Math]::Floor($Value)) {
        throw "阶乘只支持非负整数"
    }

    if ($Value -gt 170) {
        throw "阶乘超出范围，n 最大 170"
    }

    $result = 1.0
    for ($i = 2; $i -le [int]$Value; $i++) {
        $result *= $i
    }

    return $result
}



function Get-Factorial {
<#
.SYNOPSIS
    Calculates n!.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Number
    )

    $result = [bigint]1
    for ($i = 2; $i -le $Number; $i++) {
        $result *= $i
    }
    return $result
}
Set-Alias -Name 'factorial' -Value Get-Factorial
Set-Alias -Name 'f!' -Value Get-Factorial

function Get-Combination {
    [CmdletBinding()]
    param([int]$Total, [int]$Choose)

    if ($Choose -gt $Total) { throw "Choose 不能大于 Total" }
    $k = [Math]::Min($Choose, $Total - $Choose)

    # 打印展开过程
    if ($k -eq 0) { $proc = "1" } else {
        $num = ($k..1) | ForEach-Object { $Total - $_ + 1 }
        $proc = "({0}) / ({1})" -f ($num -join " * "), ((1..$k) -join " * ")
    }
    Write-Host "C($Total, $Choose) = $proc" -ForegroundColor Cyan

    # 计算
    $res = [bigint]1
    for ($i = 1; $i -le $k; $i++) { $res = ($res * ($Total - $k + $i)) / $i }
    return $res
}
Set-Alias -Name 'C' -Value Get-Combination

function Get-Permutation {
    [CmdletBinding()]
    param([int]$Total, [int]$Choose)

    if ($Choose -gt $Total) { throw "Choose 不能大于 Total" }

    # 打印展开过程
    if ($Choose -eq 0) { $proc = "1" } else {
        $proc = ((0..($Choose - 1)) | ForEach-Object { $Total - $_ }) -join " * "
    }
    Write-Host "P($Total, $Choose) = $proc" -ForegroundColor Cyan

    # 计算
    $res = [bigint]1
    for ($i = 0; $i -lt $Choose; $i++) { $res *= ($Total - $i) }
    return $res
}
Set-Alias -Name 'P' -Value Get-Permutation

function Get-GreatestCommonDivisor {
<#
.SYNOPSIS
    Calculates the greatest common divisor.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [long]$First,

        [Parameter(Mandatory = $true, Position = 1)]
        [long]$Second
    )

    $a = [Math]::Abs($First)
    $b = [Math]::Abs($Second)

    while ($b -ne 0) {
        $temp = $b
        $b = $a % $b
        $a = $temp
    }

    return $a
}
Set-Alias -Name 'gcd' -Value Get-GreatestCommonDivisor

function Get-LeastCommonMultiple {
<#
.SYNOPSIS
    Calculates the least common multiple.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [long]$First,

        [Parameter(Mandatory = $true, Position = 1)]
        [long]$Second
    )

    if ($First -eq 0 -or $Second -eq 0) {
        return 0
    }

    $gcd = Get-GreatestCommonDivisor $First $Second
    return ([bigint][Math]::Abs($First / $gcd)) * [bigint][Math]::Abs($Second)
}
Set-Alias -Name 'lcm' -Value Get-LeastCommonMultiple

function Get-Power {
<#
.SYNOPSIS
    Calculates Base ^ Exponent.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [double]$Base,

        [Parameter(Mandatory = $true, Position = 1)]
        [double]$Exponent
    )

    return (Format-MathNumber ([Math]::Pow($Base, $Exponent)))
}
Set-Alias -Name 'pow' -Value Get-Power
Set-Alias -Name '^' -Value Get-Power

function Get-SquareRoot {
<#
.SYNOPSIS
    Calculates the square root.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateScript({ $_ -ge 0 })]
        [double]$Value
    )

    return (Format-MathNumber ([Math]::Sqrt($Value)))
}
Set-Alias -Name 'sqrt' -Value Get-SquareRoot
Set-Alias -Name 'sq' -Value Get-SquareRoot
Set-Alias -Name '√' -Value Get-SquareRoot

function Get-Sum {
<#
.SYNOPSIS
    求和。

.EXAMPLE
    sum 1 2 3

.EXAMPLE
    1..100 | sum
#>
    [CmdletBinding()]
    param(
        [Parameter(Position = 0, ValueFromRemainingArguments = $true, ValueFromPipeline = $true)]
        [double[]]$Value
    )

    begin {
        $total = 0.0
        $count = 0
    }

    process {
        foreach ($item in $Value) {
            $total += $item
            $count++
        }
    }

    end {
        if ($count -eq 0) { return 0 }
        Format-MathNumber $total
    }
}
Set-Alias -Name 'sum' -Value Get-Sum
Set-Alias -Name '∑' -Value Get-Sum

function Get-PiConstant {
<#
.SYNOPSIS
    返回圆周率。

.EXAMPLE
    pi
#>
    [CmdletBinding()]
    param()

    return [Math]::PI
}
Set-Alias -Name 'pi' -Value Get-PiConstant
Set-Alias -Name 'π' -Value Get-PiConstant

function Get-Sine {
<#
.SYNOPSIS
    Calculates sine. Degrees are used by default.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [double]$Angle,

        [switch]$Radians
    )

    $angleInRadians = if ($Radians) { $Angle } else { $Angle * [Math]::PI / 180 }
    return (Format-MathNumber ([Math]::Sin($angleInRadians)))
}
Set-Alias -Name 'sin' -Value Get-Sine

function Get-Cosine {
<#
.SYNOPSIS
    Calculates cosine. Degrees are used by default.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [double]$Angle,

        [switch]$Radians
    )

    $angleInRadians = if ($Radians) { $Angle } else { $Angle * [Math]::PI / 180 }
    return (Format-MathNumber ([Math]::Cos($angleInRadians)))
}
Set-Alias -Name 'cos' -Value Get-Cosine

function Get-Tangent {
<#
.SYNOPSIS
    Calculates tangent. Degrees are used by default.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [double]$Angle,

        [switch]$Radians
    )

    $angleInRadians = if ($Radians) { $Angle } else { $Angle * [Math]::PI / 180 }
    return (Format-MathNumber ([Math]::Tan($angleInRadians)))
}
Set-Alias -Name 'tan' -Value Get-Tangent

function Get-Logarithm {
<#
.SYNOPSIS
    Calculates logarithm. Base 10 is used by default.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateScript({ $_ -gt 0 })]
        [double]$Value,

        [Parameter(Position = 1)]
        [ValidateScript({ $_ -gt 0 -and $_ -ne 1 })]
        [double]$Base = 10
    )

    return (Format-MathNumber ([Math]::Log($Value, $Base)))
}
Set-Alias -Name 'log' -Value Get-Logarithm

function Get-Logarithm10 {
<#
.SYNOPSIS
    Calculates base-10 logarithm.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateScript({ $_ -gt 0 })]
        [double]$Value
    )

    return (Format-MathNumber ([Math]::Log10($Value)))
}
Set-Alias -Name 'log10' -Value Get-Logarithm10

function Get-NaturalLogarithm {
<#
.SYNOPSIS
    Calculates natural logarithm.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateScript({ $_ -gt 0 })]
        [double]$Value
    )

    return (Format-MathNumber ([Math]::Log($Value)))
}
Set-Alias -Name 'ln' -Value Get-NaturalLogarithm

function Get-Exponential {
<#
.SYNOPSIS
    Calculates e ^ x.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [double]$Value
    )

    return (Format-MathNumber ([Math]::Exp($Value)))
}
Set-Alias -Name 'exp' -Value Get-Exponential

function Get-AbsoluteValue {
<#
.SYNOPSIS
    Calculates absolute value.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [double]$Value
    )

    return (Format-MathNumber ([Math]::Abs($Value)))
}
Set-Alias -Name 'abs' -Value Get-AbsoluteValue

function Get-RoundedNumber {
<#
.SYNOPSIS
    Rounds a number.
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [double]$Value,

        [Parameter(Position = 1)]
        [ValidateRange(0, 15)]
        [int]$Digits = 0
    )

    return (Format-MathNumber ([Math]::Round($Value, $Digits)))
}
Set-Alias -Name 'round' -Value Get-RoundedNumber

function New-Fraction {
    param([bigint]$Num, [bigint]$Den = [bigint]1)

    if ($Den -eq 0) { throw "不能除以 0" }
    if ($Den -lt 0) { $Num = -$Num; $Den = -$Den }
    if ($Num -eq 0) { return [pscustomobject]@{ Num = [bigint]0; Den = [bigint]1 } }

    $g = [System.Numerics.BigInteger]::GreatestCommonDivisor([System.Numerics.BigInteger]::Abs($Num), $Den)
    return [pscustomobject]@{ Num = $Num / $g; Den = $Den / $g }
}

function ConvertTo-FractionFromNumberText {
    param([string]$Text)

    $clean = $Text.Replace('_', '')
    if ($clean.StartsWith('.')) { $clean = "0$clean" }
    if ($clean -notmatch '^\d+(?:\.\d+)?$') { throw "分数模式不支持科学计数法或该数字格式: $Text" }
    if ($clean.Contains('.')) {
        $parts = $clean -split '\.'
        $scale = [System.Numerics.BigInteger]::Pow([bigint]10, $parts[1].Length)
        $num = [bigint]::Parse($parts[0] + $parts[1])
        return (New-Fraction $num $scale)
    }
    return (New-Fraction ([bigint]::Parse($clean)) ([bigint]1))
}

function ConvertFrom-BasicMathExpression {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Expression,

        [switch]$Fraction
    )

    $text = $Expression.Trim()
    $text = $text -replace '（', '(' -replace '）', ')' -replace '×', '*' -replace '÷', '/' -replace '−', '-' -replace '＾', '^' -replace '\s+', ''
    if ([string]::IsNullOrWhiteSpace($text)) { throw "表达式不能为空" }

    $culture = [System.Globalization.CultureInfo]::InvariantCulture
    $numberStyle = [System.Globalization.NumberStyles]::Float
    $tokens = New-Object 'System.Collections.Generic.List[object]'
    $i = 0
    $expectOperand = $true

    function Add-ImplicitMultiplyIfNeeded {
        if (-not $expectOperand) {
            $tokens.Add([pscustomobject]@{ Type = 'Operator'; Value = '*' }) | Out-Null
        }
    }

    while ($i -lt $text.Length) {
        $ch = [string]$text[$i]

        if ([char]::IsDigit($text[$i]) -or $ch -eq '.') {
            Add-ImplicitMultiplyIfNeeded
            $remaining = $text.Substring($i)
            $hexMatch = [regex]::Match($remaining, '^0[xX][0-9a-fA-F_]+')
            $binaryMatch = [regex]::Match($remaining, '^0[bB][01_]+')
            $match = [regex]::Match($remaining, '^(?:\d(?:_?\d)*(?:\.(?:\d(?:_?\d)*)?)?|\.\d(?:_?\d)*)(?:[eE][+-]?\d(?:_?\d)*)?')

            if ($hexMatch.Success) {
                $digits = $hexMatch.Value.Substring(2).Replace('_', '')
                $n = [Convert]::ToInt64($digits, 16)
                $val = if ($Fraction) { New-Fraction ([bigint]$n) } else { [double]$n }
                $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = $val }) | Out-Null
                $i += $hexMatch.Value.Length; $expectOperand = $false; continue
            }

            if ($binaryMatch.Success) {
                $digits = $binaryMatch.Value.Substring(2).Replace('_', '')
                $n = [Convert]::ToInt64($digits, 2)
                $val = if ($Fraction) { New-Fraction ([bigint]$n) } else { [double]$n }
                $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = $val }) | Out-Null
                $i += $binaryMatch.Value.Length; $expectOperand = $false; continue
            }

            if (-not $match.Success) { throw "数字格式错误，位置 $i" }
            $numberText = $match.Value
            $val = if ($Fraction) {
                ConvertTo-FractionFromNumberText $numberText
            } else {
                [double]::Parse($numberText.Replace('_', ''), $numberStyle, $culture)
            }
            $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = $val }) | Out-Null
            $i += $numberText.Length; $expectOperand = $false; continue
        }

        if ($ch -eq '(') {
            Add-ImplicitMultiplyIfNeeded
            $tokens.Add([pscustomobject]@{ Type = 'LeftParen'; Value = $ch }) | Out-Null
            $i++; $expectOperand = $true; continue
        }

        if ($ch -eq ')') {
            $tokens.Add([pscustomobject]@{ Type = 'RightParen'; Value = $ch }) | Out-Null
            $i++; $expectOperand = $false; continue
        }

        if ($ch -eq '!') {
            if ($expectOperand) { throw "操作符 '!' 前缺少数字或右括号" }
            $tokens.Add([pscustomobject]@{ Type = 'Operator'; Value = '!' }) | Out-Null
            $i++; continue
        }

        $operator = $null
        if ($ch -eq '*' -and ($i + 1) -lt $text.Length -and [string]$text[$i + 1] -eq '*') {
            $operator = '^'; $i += 2
        } elseif ('+', '-', '*', '/', '%', '^' -contains $ch) {
            $operator = $ch; $i++
        }

        if ($null -ne $operator) {
            if ($expectOperand) {
                if ($operator -eq '+' -or $operator -eq '-') { $operator = "u$operator" }
                else { throw "操作符 '$operator' 前缺少数字或右括号" }
            }
            $tokens.Add([pscustomobject]@{ Type = 'Operator'; Value = $operator }) | Out-Null
            $expectOperand = $true; continue
        }

        if ([char]::IsLetter($text[$i])) {
            $match = [regex]::Match($text.Substring($i), '^[A-Za-z]+')
            $name = $match.Value.ToLowerInvariant()
            if ($name -eq 'pi' -or $name -eq 'e') {
                if ($Fraction) { throw "分数模式不支持无理数 $name" }
                Add-ImplicitMultiplyIfNeeded
                $value = if ($name -eq 'pi') { [Math]::PI } else { [Math]::E }
                $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = $value }) | Out-Null
                $i += $match.Value.Length; $expectOperand = $false; continue
            }
            throw "'==' 只支持基础运算、括号、pi/e、0x/0b 和隐式乘法。sin、cos、tan、log、sqrt 等请作为独立函数调用。"
        }

        throw "不支持的字符 '$ch'，位置 $i"
    }

    if ($expectOperand) { throw "表达式不能以操作符结尾" }

    $precedence = @{ '+' = 1; '-' = 1; '*' = 2; '/' = 2; '%' = 2; '^' = 3; 'u+' = 4; 'u-' = 4; '!' = 5 }
    $rightAssociative = @{ '^' = $true; 'u+' = $true; 'u-' = $true }
    $output = New-Object 'System.Collections.Generic.List[object]'
    $operators = New-Object 'System.Collections.Generic.Stack[string]'

    foreach ($token in $tokens) {
        switch ($token.Type) {
            'Number' { $output.Add($token) | Out-Null }
            'Operator' {
                $op = [string]$token.Value
                while ($operators.Count -gt 0 -and $precedence.ContainsKey($operators.Peek())) {
                    $top = $operators.Peek()
                    $isRight = $rightAssociative.ContainsKey($op)
                    if (((-not $isRight) -and $precedence[$op] -le $precedence[$top]) -or
                        ($isRight -and $precedence[$op] -lt $precedence[$top])) {
                        $output.Add([pscustomobject]@{ Type = 'Operator'; Value = $operators.Pop() }) | Out-Null
                    } else { break }
                }
                $operators.Push($op)
            }
            'LeftParen' { $operators.Push('(') }
            'RightParen' {
                $foundLeftParen = $false
                while ($operators.Count -gt 0) {
                    $top = $operators.Pop()
                    if ($top -eq '(') { $foundLeftParen = $true; break }
                    $output.Add([pscustomobject]@{ Type = 'Operator'; Value = $top }) | Out-Null
                }
                if (-not $foundLeftParen) { throw "括号不匹配" }
            }
        }
    }

    while ($operators.Count -gt 0) {
        $top = $operators.Pop()
        if ($top -eq '(') { throw "括号不匹配" }
        $output.Add([pscustomobject]@{ Type = 'Operator'; Value = $top }) | Out-Null
    }

    if ($Fraction) {
        $vals = New-Object 'System.Collections.Generic.Stack[object]'
        foreach ($token in $output) {
            if ($token.Type -eq 'Number') { $vals.Push($token.Value); continue }
            $op = [string]$token.Value
            if ($op -in @('u+', 'u-')) {
                $v = $vals.Pop()
                $vals.Push($(if ($op -eq 'u-') { New-Fraction (-$v.Num) $v.Den } else { $v }))
                continue
            }
            if ($op -eq '!') {
                $v = $vals.Pop()
                if ($v.Den -ne 1 -or $v.Num -lt 0) { throw "阶乘只支持非负整数" }
                $vals.Push((New-Fraction (Get-Factorial ([int]$v.Num))))
                continue
            }
            $r = $vals.Pop(); $l = $vals.Pop()
            switch ($op) {
                '+' { $vals.Push((New-Fraction ($l.Num * $r.Den + $r.Num * $l.Den) ($l.Den * $r.Den))) }
                '-' { $vals.Push((New-Fraction ($l.Num * $r.Den - $r.Num * $l.Den) ($l.Den * $r.Den))) }
                '*' { $vals.Push((New-Fraction ($l.Num * $r.Num) ($l.Den * $r.Den))) }
                '/' { $vals.Push((New-Fraction ($l.Num * $r.Den) ($l.Den * $r.Num))) }
                '%' {
                    if ($r.Num -eq 0) { throw "不能对 0 取模" }
                    $q = [System.Numerics.BigInteger]::Divide($l.Num * $r.Den, $l.Den * $r.Num)
                    $vals.Push((New-Fraction ($l.Num * $r.Den - $q * $r.Num * $l.Den) ($l.Den * $r.Den)))
                }
                '^' {
                    if ($r.Den -ne 1) { throw "分数幂运算仅支持整数指数" }
                    $exp = [int]$r.Num
                    if ($exp -lt 0) {
                        $absExp = -$exp
                        $vals.Push((New-Fraction ([System.Numerics.BigInteger]::Pow($l.Den, $absExp)) ([System.Numerics.BigInteger]::Pow($l.Num, $absExp))))
                    } else {
                        $vals.Push((New-Fraction ([System.Numerics.BigInteger]::Pow($l.Num, $exp)) ([System.Numerics.BigInteger]::Pow($l.Den, $exp))))
                    }
                }
            }
        }
        $res = $vals.Pop()
        return $(if ($res.Den -eq 1) { "$($res.Num)" } else { "$($res.Num)/$($res.Den)" })
    }

    $values = New-Object 'System.Collections.Generic.Stack[double]'
    foreach ($token in $output) {
        if ($token.Type -eq 'Number') { $values.Push([double]$token.Value); continue }
        $op = [string]$token.Value
        if ($op -in @('u+', 'u-')) {
            $value = $values.Pop()
            if ($op -eq 'u-') { $value = -$value }
            $values.Push($value); continue
        }
        if ($op -eq '!') {
            $values.Push((Get-FactorialValue ($values.Pop()))); continue
        }
        $right = $values.Pop(); $left = $values.Pop()
        switch ($op) {
            '+' { $values.Push($left + $right) }
            '-' { $values.Push($left - $right) }
            '*' { $values.Push($left * $right) }
            '/' { if ($right -eq 0) { throw "不能除以 0" }; $values.Push($left / $right) }
            '%' { if ($right -eq 0) { throw "不能对 0 取模" }; $values.Push($left % $right) }
            '^' { $values.Push([Math]::Pow($left, $right)) }
        }
    }

    if ($values.Count -ne 1) { throw "表达式格式错误" }
    return (Format-MathNumber $values.Pop())
}

function Invoke-Calculator {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments = $true, Position = 0)]
        [string[]]$Expression,

        [Alias('f')]
        [switch]$Fraction
    )

    $source = ($Expression -join ' ').Trim()
    if ([string]::IsNullOrWhiteSpace($source)) {
        Write-Host '用法: == "(2 + 3) ^ 2"    加 -f 输出精确分数: == 1/3 + 1/6 -f' -ForegroundColor Cyan
        Write-Host '支持: + - * / % 括号 ^/** !阶乘 pi/e 0x/0b 隐式乘法；sin/log/sqrt 请用独立函数。' -ForegroundColor Gray
        return
    }

    ConvertFrom-BasicMathExpression -Expression $source -Fraction:$Fraction
}
Set-Alias -Name '==' -Value Invoke-Calculator
