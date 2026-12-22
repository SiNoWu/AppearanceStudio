#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$PackagePath,
    [Parameter(Mandatory)][string]$ValidatorPath,
    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$')]
    [string]$Repository,
    [string]$OutputPath = (Join-Path $PSScriptRoot 'dist')
)

$ErrorActionPreference = 'Stop'
$packageRoot = (Get-Item -LiteralPath $PackagePath).FullName
$validator = (Get-Item -LiteralPath $ValidatorPath).FullName
$outputRoot = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
$relativeOutput = [IO.Path]::GetRelativePath($packageRoot, $outputRoot)
if ($relativeOutput -eq '.' -or (-not [IO.Path]::IsPathRooted($relativeOutput) -and
    $relativeOutput -ne '..' -and -not $relativeOutput.StartsWith('..\'))) {
    throw 'OutputPath must be outside PackagePath.'
}

& $validator validate $packageRoot
if ($LASTEXITCODE -ne 0) { throw "Package validation failed (exit $LASTEXITCODE)." }
$manifest = Get-Content -LiteralPath (Join-Path $packageRoot 'manifest.json') -Raw | ConvertFrom-Json
$fileNames = @('manifest.json', $manifest.entry, 'LICENSE', 'nlohmann-json-LICENSE.txt')
foreach ($folder in @('locales','profile','assets')) {
    if (Test-Path -LiteralPath (Join-Path $packageRoot $folder) -PathType Container) { $fileNames += $folder }
}
$paths = $fileNames | ForEach-Object { Join-Path $packageRoot $_ }
$zipName = "$($manifest.id)-$($manifest.version).zip"
$repoUrl = "https://github.com/$Repository"
$downloadUrl = "$repoUrl/releases/download/v$($manifest.version)/$zipName"
$catalog = @([ordered]@{
    Name = $manifest.name
    InternalName = $manifest.id
    Version = $manifest.version
    Author = $manifest.author
    Punchline = 'Local appearance tools'
    Description = $manifest.description
    Games = @($manifest.games)
    ApiMajor = $manifest.api.major
    RepoUrl = $repoUrl
    DownloadLinkInstall = $downloadUrl
    DownloadLinkUpdate = $downloadUrl
})
New-Item -ItemType Directory -Path $outputRoot -Force | Out-Null
Compress-Archive -LiteralPath $paths -DestinationPath (Join-Path $outputRoot $zipName) -Force
ConvertTo-Json -InputObject $catalog -Depth 4 |
    Set-Content -LiteralPath (Join-Path $outputRoot 'pluginmaster.json') -Encoding utf8
Write-Host "Release tag: v$($manifest.version)"
Write-Host "Upload both files from $outputRoot"
Write-Host "Plugin source URL: $repoUrl/releases/latest/download/pluginmaster.json"
