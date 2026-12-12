param(
    [string]$Source = 'https://git.sourcecraft.dev/practicum/ap-physiclaai-3.git',
    [string]$Destination = (Join-Path (Split-Path $PSScriptRoot -Parent) 'course')
)
$ErrorActionPreference = 'Stop'
$revision = 'ac5cd20a16693c60f4f2a32442ea7b2aba625b3d'
$root = Split-Path $PSScriptRoot -Parent
$Destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if (Test-Path -LiteralPath $Destination) { throw 'Choose a new -Destination. Existing folders are preserved.' }

function Assert-Weight([string]$File, [string]$Expected) {
    if ((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -ne $Expected) {
        throw "Invalid checkpoint: $File. Check Git LFS and run git lfs pull in the submission repository."
    }
}
$hashes = @{
    bc_1k = 'fdcef1a77d4412c85dc91d39eb7821ad0d3bae39ae1901be1107fdccb5dc7125'
    bc_10k = '7a55f66c4ba59fa4184fd22405856b642965d10dba25dd74fb65351fd64b0c60'
}
foreach ($name in $hashes.Keys) {
    Assert-Weight (Join-Path $root "results/${name}.pt") $hashes[$name]
}
if (Test-Path -LiteralPath $Source -PathType Container) {
    # Export the committed tree only. Ignore all local changes and datasets.
    $repo = (Resolve-Path -LiteralPath $Source).Path.Replace('\','/')
    $archive = Join-Path ([IO.Path]::GetTempPath()) ("p3-" + [guid]::NewGuid() + ".zip")
    git -c "safe.directory=$repo" -C $repo archive --format=zip "--output=$archive" $revision
    if ($LASTEXITCODE) { throw "Cannot export course commit $revision" }
    try { Expand-Archive -LiteralPath $archive -DestinationPath $Destination }
    finally { Remove-Item -LiteralPath $archive }
} else {
    git clone --no-checkout -- $Source $Destination
    if ($LASTEXITCODE) { throw 'Clone failed. Supply -Source with a local course Git repository.' }
    git -C $Destination checkout --detach $revision
    if ($LASTEXITCODE) { throw "Missing course commit $revision" }
}
Assert-Weight (Join-Path $Destination 'checkpoints/rl_expert.pt') '0e2745f26362af4e22565d82729e77f8339a445d7b5d3ceb04011ba87e984b01'
foreach ($file in 'collect_data.py','train_bc.py','inference.py','visualize_episode.py','model.py','env.py') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination $Destination -Force
}
$xml = Join-Path $Destination 'assets/panda.xml'
$content = [IO.File]::ReadAllText($xml).Replace('meshdir="assets"', 'meshdir="."')
[IO.File]::WriteAllText($xml, $content, [Text.UTF8Encoding]::new($false))
foreach ($name in $hashes.Keys) {
    $dir = Join-Path $Destination "logs/$name/checkpoints"
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $root "results/${name}.pt") -Destination (Join-Path $dir 'best.pt')
}
Write-Host "Ready: $Destination"
