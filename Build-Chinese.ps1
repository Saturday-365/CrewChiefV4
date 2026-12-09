#Requires -Version 5.1
[CmdletBinding()]
param([string]$InstallerPath)

$ErrorActionPreference = 'Stop'
$version = '4.19.6.0'
$commit = 'f508fff3b43ecb5e001b6c739899c48d895a7229'
$expected = 'D7F13E9E3E518869ACFA6A7F023810FE0167B24627AA4BBE7EA0CCFF13C6486F'
$out = Join-Path $PSScriptRoot 'build-zh'
[void][IO.Directory]::CreateDirectory($out)

if (!$InstallerPath) {
    $InstallerPath = Join-Path $out "CrewChiefV4-$version.msi"
    if (!(Test-Path -LiteralPath $InstallerPath)) {
        $uri = "https://gitlab.com/api/v4/projects/mr_belowski%2FCrewChiefV4/repository/files/CrewChiefV4_installer%2FInstalls%2FCrewChiefV4-$version.msi/raw?ref=$commit&lfs=true"
        $download = Join-Path $out ([guid]::NewGuid().ToString() + '.msi')
        Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $download
        if ((Get-FileHash -LiteralPath $download).Hash -ne $expected) { throw 'Unexpected installer SHA-256.' }
        Move-Item -LiteralPath $download -Destination $InstallerPath
    }
}
$InstallerPath = (Resolve-Path -LiteralPath $InstallerPath).Path
if ((Get-FileHash -LiteralPath $InstallerPath).Hash -ne $expected) { throw 'Unexpected installer SHA-256.' }

# 管理解包只提取文件，不注册或更新系统中安装的 Crew Chief。
$stage = Join-Path $out ([guid]::NewGuid().ToString())
$argsMsi = "/a `"$InstallerPath`" /qn TARGETDIR=`"$stage`""
$msi = Start-Process msiexec.exe -ArgumentList $argsMsi -Wait -PassThru -WindowStyle Hidden
if ($msi.ExitCode -ne 0) { throw "MSI extraction failed ($($msi.ExitCode))." }
$app = Join-Path $stage 'Britton IT Ltd\CrewChiefV4'
& (Join-Path $PSScriptRoot 'localization\Build-Interface.ps1') -App $app -Stage $stage -Cache $out
$locale = Join-Path $app 'ui_text\zh-CN.txt'
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'localization\zh-CN.txt') -Destination $locale
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'LICENSE-CrewChief.txt') -Destination $app
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'README.md') -Destination (Join-Path $app 'README.zh-CN.md')

# 修改发行包内的默认语言；用户仍可在设置中另选语言。
$config = Join-Path $app 'CrewChiefV4.exe.config'
$xml = New-Object System.Xml.XmlDocument
$xml.PreserveWhitespace = $true
$xml.Load($config)
$language = $xml.SelectSingleNode("//userSettings/*/setting[@name='ui_language']/value")
if (!$language) { throw 'Missing ui_language setting.' }
$language.InnerText = 'zh-CN'
$xml.Save($config)

$zip = Join-Path $out "CrewChiefV4-$version-zh-CN.zip"
Add-Type -AssemblyName System.IO.Compression.FileSystem
$temporaryZip = Join-Path $stage 'release.zip'
[IO.Compression.ZipFile]::CreateFromDirectory($app, $temporaryZip)
Move-Item -LiteralPath $temporaryZip -Destination $zip -Force
# 仅清理本次生成且位于构建目录下的临时解包目录。
$resolvedStage = (Resolve-Path -LiteralPath $stage).Path
if ((Split-Path $resolvedStage) -eq (Resolve-Path -LiteralPath $out).Path -and
    (Split-Path $resolvedStage -Leaf) -match '^[0-9a-f-]{36}$') {
    Remove-Item -LiteralPath $resolvedStage -Recurse -Force
}
Write-Output $zip
