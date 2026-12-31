# Skills 发布与安装

| Skill | 用途 | 稳定版 |
| --- | --- | --- |
| `jx3-ui-search-cli` | 按截图或文字找剑网 3 UI 素材，预览图片，查询界面与素材的双向引用 | [版本清单](manifests/jx3-ui-search-cli.json) |

## 直接复制

[下载查图 Skill 2.0.0](https://github.com/ooccll/skills-releases/releases/download/jx3-ui-search-cli-v2.0.0/jx3-ui-search-cli.zip) 后，将完整内容解压到 `skills\jx3-ui-search-cli`，确认目录内直接包含 `SKILL.md` 和 `scripts`。也可复制整个 Skill 目录。无需单独的图库配置、启用脚本或安装包。Windows 需要 Python 3.12–3.14，预览和本机图片解码需要 Pillow。复制版后续需手动更新，请勿覆盖已有的安装器目录联接。

## 安装并自动更新

在 Windows 上使用 PowerShell 7 和 Python 3.12–3.14。无需安装 Git 或登录 GitHub。可以直接把下面这句话发给 Codex。

> 请从 https://github.com/ooccll/skills-releases 下载并检查 install.ps1，用 PowerShell 7 执行它，传入 -Name jx3-ui-search-cli。安装后检查更新器状态。保留已有同名安装和本机图库。

也可以下载 [install.ps1](https://raw.githubusercontent.com/ooccll/skills-releases/main/install.ps1)，在脚本所在目录运行以下命令。

```powershell
.\install.ps1 -Name jx3-ui-search-cli
```

可加 `-Python 'D:\Python\python.exe'` 指定解释器。安装器从对应的 GitHub Release 下载 ZIP，验证 SHA-256，建立独立 Python 环境，并在 `$CODEX_HOME\skills` 下创建目录联接。未设置 `CODEX_HOME` 时使用 `%USERPROFILE%\.codex`。遇到手动复制的同名目录或开发版联接时会停止。

安装后开启新的 Codex 会话，附图并输入以下请求。

> $jx3-ui-search-cli 帮我找到截图里的图标，核对最相近的三个候选和引用界面。

## 2.0 使用方式

直接查找本机客户端的 UI 资源。可让 AI 检测客户端，也可以单独设置重制版 HD、缘起 YQ 或无界 VK 的路径。程序优先只读内置共享图库，无需独立配置或启用步骤。共享图库不可达时静默查找本机文件。固定位置以可逆编码保存，权限由服务器控制。安装包不含游戏资源、数据库、标注、登录凭据或外部图集工具。

旧的本机库维护命令和自定义图库目录参数已移除。已有的客户端、数据库与标注保留。建库、增量更新、标注和发布由管理员使用独立工具完成。

```powershell
$homeDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$env:USERPROFILE\.codex" }
$skill = Join-Path $homeDir 'skills\jx3-ui-search-cli'
$py = 'python'
if ((Test-Path -LiteralPath "$skill\release.json") -and (Get-Item -LiteralPath $skill).LinkType -eq 'Junction') {
    $skill = (Get-Item -LiteralPath $skill).ResolvedTarget
    $py = Join-Path (Split-Path -LiteralPath $skill) 'venv\Scripts\python.exe'
}
$cli = Join-Path $skill 'scripts\search.py'
& $py -I -B -X utf8 $cli config show
& $py -I -B -X utf8 $cli config detect
& $py -I -B -X utf8 $cli info
```

## 静默更新

通过统一安装器安装即启用。每次成功使用查图或客户端配置命令时，在本地判断距上次检查是否已满 6 小时。到期后由短时子进程检查该 Skill 自己的稳定版清单。没有定时任务或常驻服务。检查只请求发行信息和所需安装包，安装依赖会访问 Python 包源。更新检查不会上传截图、检索词、路径或图库内容。

新版在单独目录中安装依赖，启动检查通过后再切换。失败时继续使用原版，满 6 小时后下次使用再试。保留上一版供回滚。已打开的 AI 会话可能需要重新开启才能加载新版指令。若工作环境限制网络或独立子进程，允许联网后可重新运行安装脚本更新。

```powershell
$homeDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$env:USERPROFILE\.codex" }
$updater = Join-Path $homeDir 'skills\jx3-ui-search-cli\scripts\skill_update.py'
python -I -B -X utf8 $updater status
```

将 `status` 换成 `pause` 暂停自动更新，`resume` 恢复，`rollback` 切回保留的上一版并暂停自动更新。只想在当前进程禁用联网检查时，设置 `$env:SKILLS_NO_UPDATE = '1'`。

版本目录和限长日志在 `%LOCALAPPDATA%\skills-releases\jx3-ui-search-cli` 下。请勿在版本目录内保存个人文件。下载地址与校验值均由本仓库发布，请仅在信任本仓库时安装。

[所有发布版本](https://github.com/ooccll/skills-releases/releases) · [机器可读目录](registry.json)
