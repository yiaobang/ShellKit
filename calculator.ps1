# ==================================
# calculator.ps1
# Math helpers for ShellKit
# ==================================

<#
.SYNOPSIS
    Calculator and math helper commands.

.DESCRIPTION
    Invoke-Calculator intentionally supports only basic arithmetic:
    +, -, *, /, %, parentheses, power (^ or **), pi/e constants,
    implicit multiplication, hex/binary literals, and numeric underscores.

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

function ConvertFrom-BasicMathExpression {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Expression
    )

    $text = $Expression.Trim()
    $text = $text -replace '（', '('
    $text = $text -replace '）', ')'
    $text = $text -replace '×', '*'
    $text = $text -replace '÷', '/'
    $text = $text -replace '−', '-'
    $text = $text -replace '＾', '^'
    $text = $text -replace '\s+', ''

    if ([string]::IsNullOrWhiteSpace($text)) {
        throw "表达式不能为空"
    }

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
                $numberText = $hexMatch.Value
                $digits = $numberText.Substring(2).Replace('_', '')
                $number = [Convert]::ToInt64($digits, 16)
                $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = [double]$number }) | Out-Null
                $i += $numberText.Length
                $expectOperand = $false
                continue
            }

            if ($binaryMatch.Success) {
                $numberText = $binaryMatch.Value
                $digits = $numberText.Substring(2).Replace('_', '')
                $number = [Convert]::ToInt64($digits, 2)
                $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = [double]$number }) | Out-Null
                $i += $numberText.Length
                $expectOperand = $false
                continue
            }

            if (-not $match.Success) {
                throw "数字格式错误，位置 $i"
            }

            $numberText = $match.Value
            $number = [double]::Parse($numberText.Replace('_', ''), $numberStyle, $culture)
            $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = $number }) | Out-Null
            $i += $numberText.Length
            $expectOperand = $false
            continue
        }

        if ($ch -eq '(') {
            Add-ImplicitMultiplyIfNeeded
            $tokens.Add([pscustomobject]@{ Type = 'LeftParen'; Value = $ch }) | Out-Null
            $i++
            $expectOperand = $true
            continue
        }

        if ($ch -eq ')') {
            $tokens.Add([pscustomobject]@{ Type = 'RightParen'; Value = $ch }) | Out-Null
            $i++
            $expectOperand = $false
            continue
        }

        $operator = $null
        if ($ch -eq '*' -and ($i + 1) -lt $text.Length -and [string]$text[$i + 1] -eq '*') {
            $operator = '^'
            $i += 2
        }
        elseif ('+', '-', '*', '/', '%', '^' -contains $ch) {
            $operator = $ch
            $i++
        }

        if ($null -ne $operator) {
            if ($expectOperand) {
                if ($operator -eq '+' -or $operator -eq '-') {
                    $operator = "u$operator"
                }
                else {
                    throw "操作符 '$operator' 前缺少数字或右括号"
                }
            }

            $tokens.Add([pscustomobject]@{ Type = 'Operator'; Value = $operator }) | Out-Null
            $expectOperand = $true
            continue
        }

        if ([char]::IsLetter($text[$i])) {
            $match = [regex]::Match($text.Substring($i), '^[A-Za-z]+')
            $name = $match.Value.ToLowerInvariant()
            if ($name -eq 'pi' -or $name -eq 'e') {
                Add-ImplicitMultiplyIfNeeded
                $value = if ($name -eq 'pi') { [Math]::PI } else { [Math]::E }
                $tokens.Add([pscustomobject]@{ Type = 'Number'; Value = $value }) | Out-Null
                $i += $match.Value.Length
                $expectOperand = $false
                continue
            }

            throw "'==' 只支持基础运算、括号、pi/e、0x/0b 和隐式乘法。sin、cos、tan、log、sqrt 等请作为独立函数调用。"
        }

        throw "不支持的字符 '$ch'，位置 $i"
    }

    if ($expectOperand) {
        throw "表达式不能以操作符结尾"
    }

    $precedence = @{
        '+'  = 1
        '-'  = 1
        '*'  = 2
        '/'  = 2
        '%'  = 2
        '^'  = 3
        'u+' = 4
        'u-' = 4
    }
    $rightAssociative = @{
        '^'  = $true
        'u+' = $true
        'u-' = $true
    }
    $output = New-Object 'System.Collections.Generic.List[object]'
    $operators = New-Object 'System.Collections.Generic.Stack[string]'

    foreach ($token in $tokens) {
        switch ($token.Type) {
            'Number' {
                $output.Add($token) | Out-Null
            }
            'Operator' {
                $op = [string]$token.Value
                while ($operators.Count -gt 0 -and $precedence.ContainsKey($operators.Peek())) {
                    $top = $operators.Peek()
                    $isRight = $rightAssociative.ContainsKey($op)
                    $shouldPop = ((-not $isRight) -and $precedence[$op] -le $precedence[$top]) -or
                                 ($isRight -and $precedence[$op] -lt $precedence[$top])
                    if (-not $shouldPop) {
                        break
                    }
                    $output.Add([pscustomobject]@{ Type = 'Operator'; Value = $operators.Pop() }) | Out-Null
                }
                $operators.Push($op)
            }
            'LeftParen' {
                $operators.Push('(')
            }
            'RightParen' {
                $foundLeftParen = $false
                while ($operators.Count -gt 0) {
                    $top = $operators.Pop()
                    if ($top -eq '(') {
                        $foundLeftParen = $true
                        break
                    }
                    $output.Add([pscustomobject]@{ Type = 'Operator'; Value = $top }) | Out-Null
                }

                if (-not $foundLeftParen) {
                    throw "括号不匹配"
                }
            }
        }
    }

    while ($operators.Count -gt 0) {
        $top = $operators.Pop()
        if ($top -eq '(') {
            throw "括号不匹配"
        }
        $output.Add([pscustomobject]@{ Type = 'Operator'; Value = $top }) | Out-Null
    }

    $values = New-Object 'System.Collections.Generic.Stack[double]'

    foreach ($token in $output) {
        if ($token.Type -eq 'Number') {
            $values.Push([double]$token.Value)
            continue
        }

        $op = [string]$token.Value
        if ($op -eq 'u+' -or $op -eq 'u-') {
            if ($values.Count -lt 1) {
                throw "一元操作符 '$op' 缺少操作数"
            }
            $value = $values.Pop()
            if ($op -eq 'u-') {
                $value = -$value
            }
            $values.Push($value)
            continue
        }

        if ($values.Count -lt 2) {
            throw "操作符 '$op' 缺少操作数"
        }

        $right = $values.Pop()
        $left = $values.Pop()

        switch ($op) {
            '+' { $values.Push($left + $right) }
            '-' { $values.Push($left - $right) }
            '*' { $values.Push($left * $right) }
            '/' {
                if ($right -eq 0) { throw "不能除以 0" }
                $values.Push($left / $right)
            }
            '%' {
                if ($right -eq 0) { throw "不能对 0 取模" }
                $values.Push($left % $right)
            }
            '^' { $values.Push([Math]::Pow($left, $right)) }
        }
    }

    if ($values.Count -ne 1) {
        throw "表达式格式错误"
    }

    return (Format-MathNumber $values.Pop())
}

function Invoke-Calculator {
<#
.SYNOPSIS
    Basic arithmetic calculator.

.DESCRIPTION
    Supports numbers, +, -, *, /, %, parentheses, power (^ or **),
    pi/e constants, implicit multiplication, hex/binary literals, and
    numeric underscores.
    It does not evaluate function names. Use separate commands such as sin,
    cos, tan, log, ln, sqrt, pow, abs, and round for those operations.

.EXAMPLE
    == 2 + 3 * 4

.EXAMPLE
    == "(2 + 3) ^ 2"

.EXAMPLE
    Invoke-Calculator "2 ** 10"

.EXAMPLE
    == "2pi + 0xff"
#>
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments = $true, Position = 0)]
        [string[]]$Expression
    )

    $source = ($Expression -join ' ').Trim()
    if ([string]::IsNullOrWhiteSpace($source)) {
        Write-Host "用法: == ""(2 + 3) ^ 2""" -ForegroundColor Cyan
        Write-Host "支持: + - * / % 括号 ^/** pi/e 0x/0b 隐式乘法；sin/log/sqrt 请用独立函数。" -ForegroundColor Gray
        return
    }

    try {
        ConvertFrom-BasicMathExpression -Expression $source
    }
    catch {
        Write-Error $_.Exception.Message
    }
}
Set-Alias -Name '==' -Value Invoke-Calculator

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

function Get-Combination {
<#
.SYNOPSIS
    Calculates C(n, r).
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Total,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Choose
    )

    if ($Choose -gt $Total) {
        throw "Choose 不能大于 Total"
    }

    $k = [Math]::Min($Choose, $Total - $Choose)
    $result = [bigint]1
    for ($i = 1; $i -le $k; $i++) {
        $result = ($result * ($Total - $k + $i)) / $i
    }
    return $result
}
Set-Alias -Name 'C' -Value Get-Combination

function Get-Permutation {
<#
.SYNOPSIS
    Calculates P(n, r).
#>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Total,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Choose
    )

    if ($Choose -gt $Total) {
        throw "Choose 不能大于 Total"
    }

    $result = [bigint]1
    for ($i = 0; $i -lt $Choose; $i++) {
        $result *= ($Total - $i)
    }
    return $result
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
