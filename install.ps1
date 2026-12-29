#Requires -Version 7.0
# Install a stable release without Git or a GitHub account.
[CmdletBinding()]
param(
    [string]$Name,
    [string]$Python = "python"
)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
if ($Name -cnotmatch '\A[a-z0-9]+(-[a-z0-9]+)*\z' -or $Name.Length -gt 64) {
    throw "请指定有效的 Skill 名称，例如 .\install.ps1 -Name jx3-ui-search-cli"
}
$pythonExe = (Get-Command -Name $Python -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$webOptions = @{}
if ($PSVersionTable.PSVersion -ge [version]'7.4') { $webOptions.OperationTimeoutSeconds = 60 }
$manifest = "https://raw.githubusercontent.com/ooccll/skills-releases/main/manifests/$Name.json"
$root = "https://github.com/ooccll/skills-releases/releases/download"
$temp = Join-Path ([IO.Path]::GetTempPath()) ("skill-install-" + [guid]::NewGuid().ToString('N'))
$json = Join-Path $temp "manifest.json"
$zip = Join-Path $temp "release.zip"
$scriptFile = Join-Path $temp "skill_update.py"
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    Invoke-WebRequest -Uri $manifest -MaximumRedirection 0 -TimeoutSec 30 -OutFile $json @webOptions
    $release = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($json)) -AsHashtable -NoEnumerate
    if ($release -isnot [Collections.IDictionary] -or $release.name -isnot [string] -or
        $release.name -cne $Name -or $release.version -isnot [string] -or
        $release.version -cnotmatch '\A(0|[1-9][0-9]*)(\.(0|[1-9][0-9]*)){2}\z' -or
        $release.sha256 -isnot [string] -or $release.sha256 -cnotmatch '\A[0-9a-f]{64}\z') {
        throw "发布清单无效，请检查 Skill 名称和稳定版本。"
    }
    $url = "$root/$Name-v$($release.version)/$Name.zip"
    if ($release.url -isnot [string] -or !$url.Equals($release.url)) {
        throw "发布清单中的下载地址与指定仓库或版本不符。"
    }
    Invoke-WebRequest -Uri $url -TimeoutSec 120 -OutFile $zip @webOptions
    if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $release.sha256) {
        throw "安装包 SHA-256 校验失败，未执行安装。"
    }

    # Only the verified bootstrap is needed here. It validates the whole archive.
    $package = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $entries = @($package.Entries | Where-Object { $_.FullName.Equals("scripts/skill_update.py") })
        if ($entries.Count -ne 1 -or $entries[0].Length -lt 1 -or $entries[0].Length -gt 1MB) {
            throw "安装包中的更新程序缺失或无效。"
        }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entries[0], $scriptFile)
    } finally {
        $package.Dispose()
    }
    & $pythonExe -I -B -X utf8 $scriptFile install --archive $zip --name $Name --version $release.version --sha256 $release.sha256
    if ($LASTEXITCODE -ne 0) { throw "安装未完成，Python 退出码为 $LASTEXITCODE。" }
} finally {
    # No recursive cleanup. These are the only files the bootstrap creates.
    if (!([IO.File]::GetAttributes($temp) -band [IO.FileAttributes]::ReparsePoint)) {
        foreach ($file in @($json, $zip, $scriptFile)) { [IO.File]::Delete($file) }
        [IO.Directory]::Delete($temp)
    }
}
