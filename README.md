# ShellKit

一个通用 PowerShell 工具箱：表达式计算器、数学快捷函数、文本编码、哈希、剪贴板、网络检测和日常命令，全部通过一个入口 `sk` 调用。

## 安装

把整个 `ShellKit` 文件夹放到 PowerShell 模块目录：

```text
C:\Users\<用户名>\Documents\PowerShell\Modules\ShellKit
```

Windows PowerShell 5.1 默认搜索的是 `Documents\WindowsPowerShell\Modules`。找不到模块时，把模块目录加入 `$env:PSModulePath`，或复制到该目录。

导入：

```powershell
Import-Module ShellKit
```

写入 profile 自动加载：

```powershell
notepad $PROFILE
# 加一行 Import-Module ShellKit
```

修改模块后重新加载：

```powershell
reload
# 或
Remove-Module ShellKit -Force; Import-Module ShellKit -Force
```

如果提示 `running scripts is disabled on this system`：

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## 帮助

```powershell
sk-help            # 列出全部别名，按分类
sk-help f!         # 看单个别名：说明、示例、参数
myhelp             # 同 sk-help
```

帮助只显示短别名，不显示内部函数名。

## 统一入口

任何别名都能挂在 `sk` 后面，参数原样透传：

```powershell
sk sin 30          # 等同 sin 30
sk sq 16           # 等同 sq 16
sk f! 6            # 等同 f! 6
sk == "1+1"        # 等同 == "1+1"
sk help            # 同 sk-help
```

## 常用示例

```powershell
== "(2 + 3) ^ 2"       # 25
== "2pi"               # 6.28318530718
== "0xff + 1"          # 256
== "2(3 + 4)"          # 14
== "6!"                # 720，后缀阶乘
== "3! ^ 2"            # 36

f! 6                   # 720，阶乘
sq 16                  # 4，平方根。sqrt 同义
^ 2 10                 # 1024，幂。pow 同义
sum 1 2 3              # 6
1..100 | sum           # 5050
pi                     # 3.14159265359
sin 30                 # 0.5，默认角度制
log 8 2                # 3
C 10 3                 # 120
gcd 48 18              # 6

b64 hello              # Base64 编码
fromb64 aGVsbG8=       # 解码
urlenc "a b+c"
json .\package.json    # 格式化 JSON
jwt "eyJ..."           # 解码 JWT，不验签

sha256 .\app.zip
hash .\app.zip MD5
strhash hello MD5
guid                   # 生成 GUID
pass 20                # 20 位强密码

unix                   # Unix 秒
fromunix 1718000000
now                    # 本地 / UTC / Unix

pwdc                   # 复制当前目录
pathc .\file.txt       # 复制绝对路径
namec .\file.txt       # 复制文件名

c.                     # VS Code 打开当前目录
take my-app            # 建目录并进入
up 3                   # 向上 3 级
~                      # 回到主目录
du                     # 子目录大小
sys                    # 系统概览

port 3000              # 端口占用
kill-port 3000         # 释放端口
tcp github.com 443
http https://example.com
dns github.com          # 域名 -> IP，可一次给多个
dns 8.8.8.8             # IP 反查域名
dns                     # 不带参数：打印用法 + 本机 IPv4
localip
ip                      # 公网 IP + 归属地
```

### 文件与效率

```powershell
zip src.zip .\src       # 打包，目录递归
extract src.zip         # 解压
big 10                  # 当前目录最大的 10 个文件
lc .\README.md          # 行 / 词 / 字符
time { git status }     # 给命令计时
watch 2 { Get-Date }    # 每 2 秒重跑一次，Ctrl+C 停
hist git                # 搜历史命令
battery                 # 电量与充电状态
dl https://example.com/a.zip    # 下载
serve 8000 .\dist       # 目录变静态站点，浏览器开 localhost:8000
```

### 交互与效率

```powershell
Get-ChildItem | pick    # 方向键选一项，回车输出对象
snip add deploy "scp -r .\dist host:/var/www"   # 存一段常用命令
snip deploy             # 显示 + 复制到剪贴板
snip run deploy         # 直接执行（{} 是占位符）
snip list               # 列出全部片段
timer 5m                # 倒计时，结束响铃
timer 90s "泡面好了"
spark 1 5 3 8 2         # ▁▅▃█▂
touch a.txt             # 新建或更新时间戳
```

`√`、`∑`、`π` 这些符号别名同样可用，但不列入帮助列表——键盘上不好敲，日常用 `sq`、`sum`、`pi` 更顺手。

## 计算器边界

`==` 支持：

- `+`、`-`、`*`、`/`、`%`
- 括号 `()`
- 幂运算 `^` 或 `**`，右结合
- 后缀阶乘 `!`，例如 `6!`、`(3+4)!`、`3! + 3!`
- 科学计数法 `1.5e3`
- 常量 `pi`、`e`
- 隐式乘法 `2pi`、`2(3 + 4)`、`(1 + 2)(3 + 4)`
- 十六进制 `0xff`、二进制 `0b1010`
- 下划线分隔 `1_000_000`

不支持 `sin(30)` 这类函数写法，用独立命令 `sin 30`、`sq 16`、`log 100`。

优先级从高到低：`!` → 一元正负 → `^` → `* / %` → `+ -`。所以 `-3!` 是 `-6`，`3! ^ 2` 是 `36`。

## 加一个命令

1. 在对应脚本里写函数，`Set-Alias` 起短别名；
2. 把别名加进 `ShellKit.psd1` 的 `AliasesToExport`；
3. 在 `help.ps1` 的 `$script:KitCatalog` 加一行（别名、分类、说明、示例）；
4. 跑 `.\build.ps1`，注册表与清单不一致会直接报错。

## 开发验证

```powershell
.\build.ps1
```

检查内容：模块清单、模块导入、核心命令 smoke tests、函数动词规范、注册表与导出别名一致性、错误路径。

## 发布

GitHub Actions：

- `.github/workflows/ci.yml`：推送 `main` 或 PR 时跑 `.\build.ps1`
- `.github/workflows/release-winget.yml`：推送版本 tag 时生成安装包、创建 Release、生成 WinGet manifest 并提交到 `microsoft/winget-pkgs`

首次自动提交前，在仓库 Actions secret 里配置 `WINGET_TOKEN`（带 `public_repo` 的 GitHub classic token）。

发版：

```powershell
# 先把 ShellKit.psd1 的 ModuleVersion 改成和 tag 一致
git tag v1.3.0
git push origin v1.3.0
```

产物：`ShellKit-1.3.0-Setup.exe`
WinGet 标识：`ShellKit.ShellKit`

## 文件结构

```text
ShellKit/
├── .github/
│   ├── scripts/New-WinGetManifest.ps1
│   └── workflows/{ci.yml,release-winget.yml}
├── installer/ShellKit.iss
├── tests/ShellKit.Tests.ps1
├── ShellKit.psd1        导出清单
├── ShellKit.psm1        入口，按顺序加载下面 6 个脚本
├── calculator.ps1       计算器与数学函数
├── tools.ps1            编辑器、端口、文件、哈希、随机、系统、计时、历史
├── text.ps1             编码、JSON、JWT、时间、剪贴板
├── network.ps1          TCP / HTTP / DNS / IP / 下载 / 静态站点
├── archive.ps1          兼容旧别名的空壳
├── help.ps1             命令注册表 + sk 入口 + 帮助
├── build.ps1            本地与 CI 的校验入口
├── LICENSE
└── README.md
```

## 许可证

MIT License。详见 [LICENSE](./LICENSE)。
