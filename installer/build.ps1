param(
    [Parameter(Mandatory)][string]$DestinationDirectory,
    [switch]$VerifyRecovery
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($DestinationDirectory)
$esiRepository = 'https://github.com/EricZhang233/EricSoftInstaller.git'
$esiRevision = '8ff650f8fcbe345c71547ad5b26c95340a313953'
$workspace = [IO.Directory]::CreateTempSubdirectory('AirPlaySmtcBridge-ESI-')
try {
    $payload = [IO.Directory]::CreateDirectory((Join-Path $workspace.FullName 'payload')).FullName
    & (Join-Path $PSScriptRoot '../build-dotnet-framework-csharp.ps1') -OutputPath (Join-Path $payload 'AirPlaySmtcBridge.exe') | Out-Host

    $esiSource = Join-Path $workspace.FullName 'esi'
    git init --quiet $esiSource
    git -C $esiSource fetch --quiet --depth=1 --no-tags $esiRepository $esiRevision
    git -C $esiSource checkout --quiet --detach $esiRevision

    $settings = @{
        Config = Join-Path $PSScriptRoot 'installer.yaml'
        PayloadPath = $payload
        DestinationPath = Join-Path $destination 'AirPlaySmtcBridge_Setup_{version}.exe'
        VerifyRecovery = $VerifyRecovery
    }
    & (Join-Path $esiSource 'build-setup.ps1') @settings
} finally {
    $workspace.Refresh()
    if ($workspace.Exists -and $workspace.Parent.FullName -eq [IO.Path]::GetTempPath().TrimEnd('\') -and
        !($workspace.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        Remove-Item -LiteralPath $workspace.FullName -Recurse -Force
    }
}
