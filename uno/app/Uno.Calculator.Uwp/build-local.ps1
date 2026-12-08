#requires -Version 7.0
<#
.SYNOPSIS
  Builds the Calculator for Uno's UWP CoreWindow host: publishes the Uno.Calculator desktop payload with
  dotnet, then packages it with Visual Studio's MSBuild (dotnet build compiles but doesn't package).

.DESCRIPTION
  Default: registers the loose layout (Developer Mode) and launches it on this PC.
  -Msix: a test-signed .msix under AppPackages, for deploy-xbox.ps1. It signs with -Thumbprint, or else with a
  certificate in CurrentUser\My whose subject is the manifest Publisher (CN=UnoUwpHostSampleTest).

  -UnoHostSrcDir is the src folder of an unoplatform/uno checkout on the UWP host branch. Uno is built from there.

.EXAMPLE
  .\build-local.ps1 -Configuration Release
  .\build-local.ps1 -Msix
#>
param(
    [switch] $Msix,
    [ValidateSet('Debug', 'Release')] [string] $Configuration = $(if ($Msix) { 'Release' } else { 'Debug' }),
    [string] $Thumbprint = $env:UNO_UWP_CERT_THUMBPRINT,
    [string] $UnoHostSrcDir = 'D:\Work\uno\uno-worktrees\skia-uwp-host-calc\src',
    [switch] $SkipPayload,
    [switch] $NoLaunch
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$env:MSBUILDDISABLENODEREUSE = '1'
$msbuild = 'C:\Program Files\Microsoft Visual Studio\18\Enterprise\MSBuild\Current\Bin\MSBuild.exe'
$project = "$root\Uno.Calculator.Uwp.csproj"
$payload = "$root\obj\CalcPayload\$Configuration\"
$UnoHostSrcDir = (Resolve-Path $UnoHostSrcDir).Path.TrimEnd('\') + '\'
$noAudit = @('/p:NuGetAudit=false', '/p:TreatWarningsAsErrors=false')
$common = @('/restore', '/p:Platform=x64', '/p:RuntimeIdentifier=win-x64', "/p:Configuration=$Configuration",
    "/p:UnoHostSrcDir=$UnoHostSrcDir", '/m', '/nr:false', '/v:m') + $noAudit

# Visual Studio's MSBuild can't build Uno's XAML generators and tasks (netstandard2.0), so dotnet builds them first.
# Uno.UI globs the generator dlls at evaluation time, so they must exist before MSBuild.exe starts.
foreach ($tool in 'Uno.UI.Tasks', 'Uno.UI.SourceGenerators') {
    dotnet msbuild "$UnoHostSrcDir\SourceGenerators\$tool\$tool.csproj" -restore /t:Build "/p:Configuration=$Configuration" /p:TargetFramework=netstandard2.0 '/p:RuntimeIdentifier=' /nr:false /v:q
    if ($LASTEXITCODE -ne 0) { throw "$tool failed ($LASTEXITCODE)" }
}

if (-not $SkipPayload) {
    # Portable, framework-dependent: the head brings the runtime and the natives. A win-x64 publish would make
    # the CommunityToolkit projects restore runtime packs for their wasm/mobile TFMs too.
    dotnet publish "$root\..\Uno.Calculator\Uno.Calculator.csproj" -f net10.0-desktop -c $Configuration --self-contained false `
        @noAudit -o $payload /v:q
    if ($LASTEXITCODE -ne 0) { throw "Calculator payload failed ($LASTEXITCODE)" }
}

if (-not (Test-Path "$root\..\..\native\bin\win32-static\CalcManager.dll")) {
    cmd /c "`"$root\..\..\native\build-win32.bat`" static"
    if ($LASTEXITCODE -ne 0) { throw "Native CalcManager build failed ($LASTEXITCODE)" }
}

if ($Msix) {
    if (-not $Thumbprint) {
        $cert = Get-ChildItem Cert:\CurrentUser\My | Where-Object { $_.Subject -eq 'CN=UnoUwpHostSampleTest' -and $_.NotAfter -gt (Get-Date) } | Select-Object -First 1
        if (-not $cert) { throw 'No CN=UnoUwpHostSampleTest certificate in CurrentUser\My: pass -Thumbprint, or run Uno''s SamplesApp.Uwp build-local.ps1 -Msix once to create it.' }
        $Thumbprint = $cert.Thumbprint
    }
    $started = Get-Date
    & $msbuild $project @common /t:Publish /p:GenerateAppxPackageOnBuild=true /p:AppxPackageSigningEnabled=true `
        "/p:PackageCertificateThumbprint=$Thumbprint" "/bl:$root\msbuild-msix.binlog"
    if ($LASTEXITCODE -ne 0) { throw "MSBuild failed ($LASTEXITCODE)" }

    $package = Get-ChildItem "$root\AppPackages" -Recurse -Filter *.msix | Sort-Object LastWriteTime | Select-Object -Last 1
    if (-not $package -or $package.LastWriteTime -lt $started) { throw 'MSBuild wrote no new .msix' }
    Write-Host "MSIX: $($package.FullName) ($([math]::Round($package.Length / 1MB)) MB)"
    return
}

& $msbuild $project @common "/bl:$root\msbuild-$($Configuration.ToLowerInvariant()).binlog"
if ($LASTEXITCODE -ne 0) { throw "MSBuild failed ($LASTEXITCODE)" }

# Register the loose layout: same bits as the package, no signing needed, Developer Mode required.
$manifest = Get-ChildItem "$root\bin\x64\$Configuration" -Recurse -Filter AppxManifest.xml | Select-Object -First 1 -ExpandProperty FullName
if (-not $manifest) { throw "No AppxManifest.xml under bin\x64\$Configuration" }

# Hard-linked output keeps the ACLs of the original files, which an AppContainer can't read: grant ALL APPLICATION PACKAGES.
icacls (Split-Path $manifest) /grant '*S-1-15-2-1:(OI)(CI)(RX)' /T /C /Q | Out-Null
Get-AppxPackage UnoPlatform.Calculator.Uwp | Remove-AppxPackage
Add-AppxPackage -Register $manifest
$pkg = Get-AppxPackage UnoPlatform.Calculator.Uwp
Write-Host "PFN: $($pkg.PackageFamilyName)"
if (-not $NoLaunch) { Start-Process "shell:AppsFolder\$($pkg.PackageFamilyName)!App" }
