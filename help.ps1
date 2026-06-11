# ==================================
# help.ps1
# 📖 自定义帮助系统 (PowerShell 规范命名)
# ==================================

<#
.SYNOPSIS
    ShellKit 工具箱帮助系统

.DESCRIPTION
    提供友好的命令查询和使用说明

.EXAMPLE
    help              # 列出所有函数
    help Get-Combination       # 查看 Get-Combination (别名 C) 函数用法
    help Invoke-Calculator     # 查看计算器用法
#>

$Global:ToolHelp = @{
    # ========== VSCode / Editor ==========
    "Open-VSCode"         = "用 VSCode 打开当前目录"
    "c."                  = "Open-VSCode 别名"
    "vscode"              = "Open-VSCode 别名"
    "Open-Explorer"       = "用资源管理器打开当前目录"
    "e."                  = "Open-Explorer 别名"
    "Edit-Profile"        = "打开 PowerShell Profile 进行编辑"
    "profile"             = "Edit-Profile 别名"
    "Edit-Tools"          = "打开 tools.ps1 进行编辑"
    "toolbox"             = "Edit-Tools 别名"
    "Edit-Calculator"     = "打开 calculator.ps1 进行编辑"
    "calcbox"             = "Edit-Calculator 别名"
    "Edit-Help"           = "打开 help.ps1 进行编辑"
    "helpbox"             = "Edit-Help 别名"

    # ========== 系统管理 ==========
    "Update-Profile"      = "重新加载 PowerShell 配置"
    "Reload-Profile"      = "Update-Profile 兼容别名"
    "reload"              = "Update-Profile 别名"
    "Get-CommandPath"     = "查看命令的路径和类型"
    "which"               = "Get-CommandPath 别名"
    "Test-Network"        = "快速检查网络连接"
    "online"              = "Test-Network 别名"

    # ========== 目录操作 ==========
    "New-Directory"       = "创建目录并直接进入"
    "take"                = "New-Directory 别名"
    "mkcd"                = "New-Directory 别名"
    "Get-DirectorySize"   = "查看当前目录各文件夹大小"
    "du"                  = "Get-DirectorySize 别名"

    # ========== 端口 / 进程 ==========
    "Get-PortInfo"        = "查看端口占用情况"
    "port"                = "Get-PortInfo 别名"
    "Stop-Port"           = "强制释放被占用的端口"
    "kill-port"           = "Stop-Port 别名"
    "Get-ProcessInfo"     = "查看进程的详细信息"
    "pid-info"            = "Get-ProcessInfo 别名"

    # ========== 文件操作 ==========
    "Backup-File"         = "备份文件（自动添加时间戳）"
    "bak"                 = "Backup-File 别名"
    "Expand-ArchiveFile"  = "自动解压缩文件"
    "extract"             = "Expand-ArchiveFile 别名"

    # ========== 进制转换 ==========
    "ConvertTo-Hexadecimal" = "十进制转十六进制"
    "hex"                 = "ConvertTo-Hexadecimal 别名"
    "ConvertTo-Binary"    = "十进制转二进制"
    "bin"                 = "ConvertTo-Binary 别名"

    # ========== 哈希 / ID ==========
    "Get-FileHashValue"   = "计算文件哈希，默认 SHA256"
    "hash"                = "Get-FileHashValue 别名"
    "Get-SHA256Hash"      = "计算文件 SHA256"
    "sha256"              = "Get-SHA256Hash 别名"
    "Get-MD5Hash"         = "计算文件 MD5"
    "md5"                 = "Get-MD5Hash 别名"
    "Get-SHA1Hash"        = "计算文件 SHA1"
    "sha1"                = "Get-SHA1Hash 别名"
    "Get-StringHash"      = "计算字符串哈希，默认 SHA256"
    "strhash"             = "Get-StringHash 别名"
    "New-GuidText"        = "生成 GUID/UUID 字符串"
    "guid"                = "New-GuidText 别名"
    "uuid"                = "New-GuidText 别名"

    # ========== 文本 / 编码 ==========
    "ConvertTo-Base64"    = "将文本编码为 Base64"
    "b64"                 = "ConvertTo-Base64 别名"
    "ConvertFrom-Base64"  = "将 Base64 解码为 UTF-8 文本"
    "fromb64"             = "ConvertFrom-Base64 别名"
    "ConvertTo-UrlEncoded" = "URL 编码"
    "urlenc"              = "ConvertTo-UrlEncoded 别名"
    "ConvertFrom-UrlEncoded" = "URL 解码"
    "urldec"              = "ConvertFrom-UrlEncoded 别名"
    "Format-JsonText"     = "格式化 JSON 文本或文件"
    "json"                = "Format-JsonText 别名"
    "Compress-JsonText"   = "压缩 JSON 文本或文件"
    "minjson"             = "Compress-JsonText 别名"
    "ConvertFrom-Jwt"     = "解码 JWT header/payload，不验证签名"
    "jwt"                 = "ConvertFrom-Jwt 别名"

    # ========== 时间 / 剪贴板 / 随机 ==========
    "Get-UnixTime"        = "当前 Unix 秒时间戳"
    "unix"                = "Get-UnixTime 别名"
    "Get-UnixMillisecond" = "当前 Unix 毫秒时间戳"
    "unixms"              = "Get-UnixMillisecond 别名"
    "ConvertFrom-UnixTime" = "Unix 时间戳转本地时间和 UTC"
    "fromunix"            = "ConvertFrom-UnixTime 别名"
    "Get-CurrentTimeInfo" = "显示当前本地时间、UTC 和 Unix 时间戳"
    "now"                 = "Get-CurrentTimeInfo 别名"
    "Copy-CurrentPath"    = "复制当前目录路径到剪贴板"
    "pwdc"                = "Copy-CurrentPath 别名"
    "Copy-ItemPath"       = "复制文件/目录绝对路径到剪贴板"
    "pathc"               = "Copy-ItemPath 别名"
    "Copy-ItemName"       = "复制文件/目录名称到剪贴板"
    "namec"               = "Copy-ItemName 别名"
    "New-RandomString"    = "生成随机字符串"
    "randstr"             = "New-RandomString 别名"
    "New-RandomHex"       = "生成随机十六进制字符串"
    "randhex"             = "New-RandomHex 别名"

    # ========== 轻量网络 ==========
    "Test-TcpPort"        = "测试 TCP host:port 是否可连接"
    "tcp"                 = "Test-TcpPort 别名"
    "Test-HttpEndpoint"   = "测试 HTTP 端点状态"
    "http"                = "Test-HttpEndpoint 别名"
    "Resolve-HostName"    = "解析域名/IP"
    "dns"                 = "Resolve-HostName 别名"
    "Get-LocalIPAddress"  = "查看本机 IPv4 地址"
    "localip"             = "Get-LocalIPAddress 别名"

    # ========== 组合数学 ==========
    "Get-Combination"     = "组合数 C(n,r)"
    "C"                   = "Get-Combination 别名"
    "Get-Permutation"     = "排列数 P(n,r)"
    "P"                   = "Get-Permutation 别名"
    "Get-GreatestCommonDivisor" = "最大公约数"
    "gcd"                 = "Get-GreatestCommonDivisor 别名"
    "Get-LeastCommonMultiple" = "最小公倍数"
    "lcm"                 = "Get-LeastCommonMultiple 别名"
    "Get-Factorial"       = "阶乘计算"
    "factorial"           = "Get-Factorial 别名"

    # ========== 基础计算器 ==========
    "Invoke-Calculator"   = "基础表达式计算器，只支持 + - * / % 括号和 ^"
    "=="                  = "Invoke-Calculator 别名"

    # ========== 独立数学函数 ==========
    "Get-Power"           = "幂运算"
    "pow"                 = "Get-Power 别名"
    "Get-SquareRoot"      = "平方根"
    "sqrt"                = "Get-SquareRoot 别名"
    "Get-Sine"            = "正弦函数，默认角度制"
    "sin"                 = "Get-Sine 别名"
    "Get-Cosine"          = "余弦函数，默认角度制"
    "cos"                 = "Get-Cosine 别名"
    "Get-Tangent"         = "正切函数，默认角度制"
    "tan"                 = "Get-Tangent 别名"
    "Get-Logarithm"       = "对数，默认以 10 为底"
    "log"                 = "Get-Logarithm 别名"
    "Get-Logarithm10"     = "常用对数 log10"
    "log10"               = "Get-Logarithm10 别名"
    "Get-NaturalLogarithm" = "自然对数"
    "ln"                  = "Get-NaturalLogarithm 别名"
    "Get-Exponential"     = "自然指数 e^x"
    "exp"                 = "Get-Exponential 别名"
    "Get-AbsoluteValue"   = "绝对值"
    "abs"                 = "Get-AbsoluteValue 别名"
    "Get-RoundedNumber"   = "四舍五入"
    "round"               = "Get-RoundedNumber 别名"
}

function Get-YiaobangHelp {
<#
.SYNOPSIS
    显示帮助信息

.DESCRIPTION
    查看所有可用函数或特定函数的用法

.PARAMETER Name
    函数名称（可选）

.EXAMPLE
    help              # 显示所有函数列表
    help C            # 显示 C 函数的帮助
    help ==           # 显示计算器用法
#>
    param([string]$Name)

    if ([string]::IsNullOrEmpty($Name)) {
        # 显示所有函数列表
        Write-Host ""
        Write-Host "╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
        Write-Host "║             🛠️  ShellKit PowerShell 工具箱使用说明             ║" -ForegroundColor Cyan
        Write-Host "╚═══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

        # 按类别显示
        $categories = @{
            "📝 编辑器"        = @("Open-VSCode", "c.", "Open-Explorer", "e.", "Edit-Profile", "profile", "Edit-Tools", "toolbox", "Edit-Calculator", "calcbox", "Edit-Help", "helpbox")
            "⚙️  系统"         = @("Update-Profile", "reload", "Reload-Profile", "Get-CommandPath", "which", "Test-Network", "online")
            "📂 目录"          = @("New-Directory", "take", "mkcd", "Get-DirectorySize", "du")
            "🔌 网络"          = @("Get-PortInfo", "port", "Stop-Port", "kill-port", "Get-ProcessInfo", "pid-info")
            "📋 文件"          = @("Backup-File", "bak", "Expand-ArchiveFile", "extract")
            "🔢 进制"          = @("ConvertTo-Hexadecimal", "hex", "ConvertTo-Binary", "bin")
            "🔐 哈希/ID"       = @("Get-FileHashValue", "hash", "Get-SHA256Hash", "sha256", "Get-MD5Hash", "md5", "Get-SHA1Hash", "sha1", "Get-StringHash", "strhash", "New-GuidText", "guid", "uuid")
            "🧾 文本/编码"     = @("ConvertTo-Base64", "b64", "ConvertFrom-Base64", "fromb64", "ConvertTo-UrlEncoded", "urlenc", "ConvertFrom-UrlEncoded", "urldec", "Format-JsonText", "json", "Compress-JsonText", "minjson", "ConvertFrom-Jwt", "jwt")
            "⏱️ 时间/剪贴板"   = @("Get-UnixTime", "unix", "Get-UnixMillisecond", "unixms", "ConvertFrom-UnixTime", "fromunix", "Get-CurrentTimeInfo", "now", "Copy-CurrentPath", "pwdc", "Copy-ItemPath", "pathc", "Copy-ItemName", "namec", "New-RandomString", "randstr", "New-RandomHex", "randhex")
            "🌐 轻量网络"      = @("Test-TcpPort", "tcp", "Test-HttpEndpoint", "http", "Resolve-HostName", "dns", "Get-LocalIPAddress", "localip")
            "📐 数学"          = @("Get-Combination", "C", "Get-Permutation", "P", "Get-GreatestCommonDivisor", "gcd", "Get-LeastCommonMultiple", "lcm", "Get-Factorial", "factorial")
            "🧮 计算器"        = @("Invoke-Calculator", "==")
            "∑ 独立函数"       = @("Get-Power", "pow", "Get-SquareRoot", "sqrt", "Get-Sine", "sin", "Get-Cosine", "cos", "Get-Tangent", "tan", "Get-Logarithm", "log", "Get-NaturalLogarithm", "ln", "Get-Logarithm10", "log10", "Get-Exponential", "exp", "Get-AbsoluteValue", "abs", "Get-RoundedNumber", "round")
        }

        foreach ($category in $categories.GetEnumerator()) {
            Write-Host ""
            Write-Host $category.Key -ForegroundColor Green

            foreach ($cmd in $category.Value) {
                if ($ToolHelp.ContainsKey($cmd)) {
                    $desc = $ToolHelp[$cmd]
                    Write-Host "  • $($cmd.PadRight(15)) - $desc" -ForegroundColor White
                }
            }
        }

        Write-Host ""
        Write-Host "💡 输入 'help <函数名>' 查看具体用法，例如: help C" -ForegroundColor Yellow
        Write-Host ""
        return
    }

    # 显示特定函数的帮助
    if ($ToolHelp.ContainsKey($Name)) {
        Write-Host ""
        Write-Host "┌───────────────────────────────────────────┐" -ForegroundColor Cyan
        Write-Host "│ 🔍 函数: $($Name.PadRight(35))│" -ForegroundColor Cyan
        Write-Host "└───────────────────────────────────────────┘" -ForegroundColor Cyan

        Write-Host ""
        Write-Host "说明: $($ToolHelp[$Name])" -ForegroundColor White
        Write-Host ""

        # 调用标准 PowerShell 帮助
        try {
            Get-Help $Name -ErrorAction SilentlyContinue |
            Format-List -Property NAME, SYNOPSIS, DESCRIPTION, INPUTS, OUTPUTS, @{
                Label = "例子"
                Expression = { $_.Examples }
            }
        } catch {
            Write-Host "（此函数没有详细帮助信息）" -ForegroundColor Gray
        }
    } else {
        Write-Host ""
        Write-Host "❌ 未找到函数: '$Name'" -ForegroundColor Red
        Write-Host "💡 输入 'help' 查看所有可用函数" -ForegroundColor Yellow
        Write-Host ""
    }
}
Set-Alias -Name "help" -Value Get-YiaobangHelp
