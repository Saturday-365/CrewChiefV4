#Requires -Version 5.1
param(
    [Parameter(Mandatory)][string]$App,
    [Parameter(Mandatory)][string]$Stage,
    [Parameter(Mandatory)][string]$Cache
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Get-BuildPackage($Name, $Version, $Hash) {
    $id = "$Name.$Version"
    $package = Join-Path $Cache "$id.nupkg"
    if (!(Test-Path -LiteralPath $package)) {
        $download = Join-Path $Stage "$id.nupkg"
        Invoke-WebRequest -UseBasicParsing "https://api.nuget.org/v3-flatcontainer/$Name/$Version/$id.nupkg" -OutFile $download
        if ((Get-FileHash $download).Hash -ne $Hash) { throw "Invalid download: $id" }
        Move-Item -LiteralPath $download -Destination $package
    }
    if ((Get-FileHash $package).Hash -ne $Hash) { throw "Invalid package: $id" }
    $directory = Join-Path $Stage $id
    [IO.Compression.ZipFile]::ExtractToDirectory($package, $directory)
    return $directory
}

# 从确切的发布提交导出代码，避免将本机源码缓存的改动带入发行包。
$revision = '18f417803305b7142d9932573e2578472faaecda'
$repo = Join-Path $Cache 'upstream-4.19.6.0'
if (!(Test-Path -LiteralPath (Join-Path $repo '.git'))) {
    git clone --quiet --filter=blob:none --no-checkout --depth=1 --branch 4.19.6.0 https://gitlab.com/mr_belowski/CrewChiefV4.git $repo
    if ($LASTEXITCODE) { throw 'Cannot fetch the official release source.' }
}
$inputs = @(':(glob)CrewChiefV4/**/*.cs', 'CrewChiefV4/CrewChiefV4.csproj', 'CrewChiefV4/engineer_edited.ico')
$source = Join-Path $Stage 'src'
[void][IO.Directory]::CreateDirectory($source)
git -C $source --git-dir="$repo/.git" --work-tree=. restore --source=$revision --worktree --ignore-skip-worktree-bits -- @inputs
if ($LASTEXITCODE) { throw 'Cannot export the official release source.' }
Push-Location $source
try {
    git --work-tree=. --git-dir="$repo/.git" apply --ignore-space-change (Join-Path $PSScriptRoot 'action-list-spacing.patch')
    if ($LASTEXITCODE) { throw 'Cannot apply the action list layout change.' }
} finally { Pop-Location }

$compiler = Get-BuildPackage 'microsoft.net.compilers.toolset' '4.11.0' 'DB165C75F0D0386D078D01448F96C93F8222320633E4FE828F5D1BF8C99B7D6F'
$framework = Get-BuildPackage 'microsoft.netframework.referenceassemblies.net48' '1.0.3' '8A7E348538E7EB91351696911689F49E3D4F63F8BAB517432BBE159B8B1104A2'
$refDir = Join-Path $framework 'build\.NETFramework\v4.8'
$project = Join-Path $source 'CrewChiefV4'
$projectXml = [xml](Get-Content -Raw -LiteralPath (Join-Path $project 'CrewChiefV4.csproj'))
$output = Join-Path $Stage 'CrewChiefV4.exe'
$rsp = @('/nologo','/nostdlib+','/target:winexe','/platform:anycpu','/optimize+','/unsafe+','/deterministic+','/debug:pdbonly','/langversion:7.2',
    "/out:`"$output`"", "/win32icon:`"$project\engineer_edited.ico`"", "/pathmap:`"$Stage=/_/build`"")
$release = $projectXml.Project.PropertyGroup | Where-Object { $_.Condition -like "*== 'Release|AnyCPU'*" }
$rsp += '/define:' + ($release.DefineConstants -replace '\s','')

# 复用官方 MSI 的嵌入资源和运行库，同版本的字体修改只需重新编译主程序。
$original = [Reflection.Assembly]::Load([IO.File]::ReadAllBytes((Join-Path $App 'CrewChiefV4.exe')))
foreach ($resourceName in $original.GetManifestResourceNames()) {
    $resourceFile = Join-Path $Stage $resourceName
    $inputStream = $original.GetManifestResourceStream($resourceName)
    $outputStream = [IO.File]::Create($resourceFile)
    try { $inputStream.CopyTo($outputStream) } finally { $outputStream.Dispose(); $inputStream.Dispose() }
    $rsp += "/resource:`"$resourceFile`",$resourceName"
}
foreach ($name in $original.GetReferencedAssemblies().Name) {
    $reference = Join-Path $App "$name.dll"
    if (!(Test-Path -LiteralPath $reference)) { $reference = Join-Path $refDir "$name.dll" }
    $rsp += "/reference:`"$reference`""
}
$rsp += "/reference:`"$refDir\Facades\netstandard.dll`""
$rsp += "/reference:`"$refDir\Facades\System.Runtime.dll`""
foreach ($item in $projectXml.SelectNodes('//*[local-name()="Compile" and @Include]')) {
    $rsp += '"'+(Join-Path $project $item.Include)+'"'
}
$responseFile = Join-Path $Stage 'compile.rsp'
[IO.File]::WriteAllLines($responseFile, [string[]]$rsp, [Text.UTF8Encoding]::new($true))
& (Join-Path $compiler 'tasks\net472\csc.exe') /noconfig "@$responseFile"
if ($LASTEXITCODE) { throw 'Cannot compile the localized interface.' }
Copy-Item -LiteralPath $output,(Join-Path $Stage 'CrewChiefV4.pdb') -Destination $App -Force
