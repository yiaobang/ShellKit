# ==================================
# archive.ps1
# 压缩包处理 (PowerShell 规范命名)
# ==================================

<#
.SYNOPSIS
    自动解压文件

.DESCRIPTION
    支持多种压缩格式的自动解压
    此模块中的解压函数在 tools.ps1 中定义为 Expand-ArchiveFile
    本文件保留以兼容旧版本

.NOTES
    Version: 2.1
#>

# 注意：主要的解压功能现已在 tools.ps1 中实现为 Expand-ArchiveFile
# 以下是向后兼容的别名指向
Set-Alias -Name "expand" -Value Expand-ArchiveFile -ErrorAction SilentlyContinue