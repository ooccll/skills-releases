# Skills 发布与安装

| Skill | 用途 | 稳定版 |
| --- | --- | --- |
| `jx3-ui-search-cli` | 按截图或文字找剑网 3 UI 素材，预览图片，查询界面与素材的双向引用 | [版本清单](manifests/jx3-ui-search-cli.json) |

## 安装

在 Windows 上使用 PowerShell 7 和 Python 3.12–3.14。无需安装 Git 或登录 GitHub。可以直接把下面这句话发给 Codex。

> 请从 https://github.com/ooccll/skills-releases 下载并检查 install.ps1，用 PowerShell 7 执行它，传入 -Name jx3-ui-search-cli。安装后检查更新器状态。保留已有同名安装和本机图库。

也可以下载 [install.ps1](https://raw.githubusercontent.com/ooccll/skills-releases/main/install.ps1)，在脚本所在目录运行以下命令。

```powershell
.\install.ps1 -Name jx3-ui-search-cli
```

可加 `-Python 'D:\Python\python.exe'` 指定解释器。安装器从对应的 GitHub Release 下载 ZIP，验证 SHA-256，建立独立 Python 环境，并在 `$CODEX_HOME\skills` 下创建目录联接。未设置 `CODEX_HOME` 时使用 `%USERPROFILE%\.codex`。遇到手动复制的同名目录或开发版联接时会停止。

安装后开启新的 Codex 会话，附图并输入以下请求。

> $jx3-ui-search-cli 帮我在本机图库里找截图上的图标，核对最相近的三张图片和引用界面。

安装包不含游戏素材、图库、标注或外部图集工具。查询需要本机已有索引。可以直接提供含 `catalog.sqlite3` 的 `libraries` 目录。若使用桌面工具登记的客户端且图库有自定义子目录，按 Skill 内的图库说明设置 `JX3_UI_LIBRARY_SUBDIR`。只有明确要求维护图库时才会建库或更新索引。

## 静默更新

安装即启用。每次使用查图或图库维护脚本时，在本地判断距上次检查是否已满 6 小时。到期后由短时子进程检查该 Skill 自己的稳定版清单。没有定时任务或常驻服务。检查只请求发行信息和所需安装包，安装依赖会访问 Python 包源。截图、检索词、路径和图库内容留在本机。

新版在单独目录中安装依赖，启动检查通过后再切换。失败时继续使用原版，满 6 小时后下次使用再试。保留上一版供回滚。已打开的 AI 会话可能需要重新开启才能加载新版指令。若工作环境限制网络或独立子进程，允许联网后可重新运行安装脚本更新。

```powershell
$homeDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$env:USERPROFILE\.codex" }
$updater = Join-Path $homeDir 'skills\jx3-ui-search-cli\scripts\skill_update.py'
python -I -B -X utf8 $updater status
```

将 `status` 换成 `pause` 暂停自动更新，`resume` 恢复，`rollback` 切回保留的上一版并暂停自动更新。只想在当前进程禁用联网检查时，设置 `$env:SKILLS_NO_UPDATE = '1'`。

版本目录和限长日志在 `%LOCALAPPDATA%\skills-releases\jx3-ui-search-cli` 下。请勿在版本目录内保存个人文件。下载地址与校验值均由本仓库发布，请仅在信任本仓库时安装。

[所有发布版本](https://github.com/ooccll/skills-releases/releases) · [机器可读目录](registry.json)
