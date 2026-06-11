# ShellKit

ShellKit 是一个面向日常开发和命令行工作的 PowerShell 工具箱。它保持单模块发布，内部按脚本文件分区，方便直接放到 GitHub、PowerShell 模块目录或后续打包发布。

## 功能

- 基础计算器：`==`，支持基础运算、括号、幂运算、`pi/e`、隐式乘法、`0x/0b`
- 数学函数：`sqrt`、`pow`、`sin`、`cos`、`tan`、`log`、`C`、`P`、`gcd`、`lcm`
- 文件和哈希：`bak`、`extract`、`sha256`、`md5`、`sha1`、`hash`
- 文本和编码：`b64`、`fromb64`、`urlenc`、`urldec`、`json`、`minjson`、`jwt`
- 时间和随机值：`unix`、`unixms`、`fromunix`、`now`、`guid`、`uuid`、`randstr`、`randhex`
- 剪贴板和路径：`pwdc`、`pathc`、`namec`
- 开发快捷命令：`vscode`、`e.`、`profile`、`reload`、`which`、`take`、`du`
- 网络和进程：`port`、`kill-port`、`pid-info`、`tcp`、`http`、`dns`、`localip`

## 安装

把整个 `ShellKit` 文件夹放到 PowerShell 模块目录，例如：

```text
C:\Users\<你的用户名>\Documents\PowerShell\Modules\ShellKit
```

当前项目已经位于：

```text
C:\Users\yiaob\OneDrive\文档\PowerShell\Modules\ShellKit
```

如果使用 Windows PowerShell 5.1，它默认搜索的是：

```text
C:\Users\<你的用户名>\Documents\WindowsPowerShell\Modules
```

如果 5.1 找不到模块，可以把当前模块目录加入 `$env:PSModulePath`，或把 `ShellKit` 文件夹复制到 `WindowsPowerShell\Modules`。

## 导入

当前会话导入：

```powershell
Import-Module ShellKit
```

写入 profile 后自动导入：

```powershell
notepad $PROFILE

Import-Module ShellKit
```

修改后重新加载：

```powershell
Remove-Module ShellKit -Force -ErrorAction SilentlyContinue
Import-Module ShellKit -Force
```

检查模块是否能被发现：

```powershell
Get-Module -ListAvailable ShellKit
```

如果遇到 `running scripts is disabled on this system`，这是执行策略拦截脚本模块。可以按需设置当前用户策略：

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## 示例

```powershell
== "(2 + 3) ^ 2"       # 25
== "2pi"               # 6.28318530718
== "0xff + 1"          # 256
== "2(3 + 4)"          # 14
sqrt 16                # 4
sin 30                 # 0.5，默认角度制
log 8 2                # 3
C 10 3                 # 120

sha256 .\app.zip       # 文件 SHA256
md5 .\app.zip          # 文件 MD5
hash .\app.zip SHA512  # 指定算法
strhash "hello" MD5    # 字符串哈希

guid                   # 生成 GUID
uuid -NoHyphen         # 生成无连字符 UUID
randstr 32             # 随机字符串
randhex 16             # 随机十六进制

b64 "hello"            # Base64 编码
fromb64 "aGVsbG8="     # Base64 解码
urlenc "a b+c"         # URL 编码
urldec "a%20b%2Bc"     # URL 解码
json .\package.json    # 格式化 JSON
minjson .\data.json    # 压缩 JSON
jwt "eyJ..."           # 解码 JWT，不验证签名

unix                   # 当前 Unix 秒
unixms                 # 当前 Unix 毫秒
fromunix 1718000000    # Unix 时间戳转时间
now                    # 当前本地时间 / UTC / Unix

pwdc                   # 复制当前目录路径
pathc .\file.txt       # 复制文件绝对路径
namec .\file.txt       # 复制文件名

vscode                 # 用 VS Code 打开当前目录
e.                     # 用资源管理器打开当前目录
take my-project        # 创建目录并进入
du                     # 查看当前目录子目录大小

port 3000              # 查看端口占用
kill-port 3000         # 释放端口
tcp github.com 443     # 测试 TCP 端口
http https://example.com # 测试 HTTP 状态
dns github.com         # 解析域名
localip                # 查看本机 IPv4
```

## 计算器边界

`==` 只支持基础表达式：

- `+`、`-`、`*`、`/`、`%`
- 括号 `()`
- 幂运算 `^` 或 `**`
- 科学计数法，例如 `1.5e3`
- 常量 `pi` 和 `e`
- 隐式乘法，例如 `2pi`、`2(3 + 4)`、`(1 + 2)(3 + 4)`
- 十六进制和二进制数字，例如 `0xff`、`0b1010`
- 数字下划线分隔符，例如 `1_000_000`

不支持 `sin(30)`、`log(100)`、`sqrt(16)` 这种函数写法。请用独立命令：

```powershell
sin 30
log 100
sqrt 16
```

## 开发验证

运行构建检查：

```powershell
.\build.ps1
```

检查内容包括：

- `Test-ModuleManifest`
- 模块导入
- 核心命令 smoke tests
- 函数动词检查

## 发布

仓库已经包含 GitHub Actions：

- `.github/workflows/ci.yml`：推送到 `main` 或创建 PR 时运行 `.\build.ps1`
- `.github/workflows/release-winget.yml`：推送版本 tag 时生成安装包、创建 GitHub Release、生成 WinGet manifest，并提交到 `microsoft/winget-pkgs`

首次自动提交 WinGet 前，需要在 GitHub 仓库里添加 Actions secret：

```text
WINGET_TOKEN
```

这个 token 用于让 WingetCreate 向 `microsoft/winget-pkgs` 创建 PR。公开仓库通常使用带 `public_repo` 权限的 GitHub classic token。

发布新版本：

```powershell
git tag v1.0.0
git push origin v1.0.0
```

Actions 会生成：

```text
ShellKit-1.0.0-Setup.exe
```

WinGet 包标识符：

```text
yiaobang.ShellKit
```

也可以在 GitHub 的 Actions 页面手动运行 `Release and WinGet` workflow。

## 文件结构

```text
ShellKit/
├── .github/
│   ├── scripts/
│   │   └── New-WinGetManifest.ps1
│   └── workflows/
│       ├── ci.yml
│       └── release-winget.yml
├── installer/
│   └── ShellKit.iss
├── ShellKit.psd1
├── ShellKit.psm1
├── calculator.ps1
├── tools.ps1
├── text.ps1
├── network.ps1
├── archive.ps1
├── help.ps1
├── build.ps1
├── LICENSE
├── README.md
└── tests/
    └── ShellKit.Tests.ps1
```

## 许可证

MIT License。详见 [LICENSE](./LICENSE)。
