param(
	[Parameter(Mandatory)][ValidateSet('upload', 'release')][string] $Phase,
	[Parameter(Mandatory)][string] $PackageFolder
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

$packages = @(Get-ChildItem $PackageFolder -Recurse -File | Where-Object Extension -in '.msixupload', '.msixbundle', '.msix')
if ($packages.Count -ne 1) {
	throw "Expected one MSIX package in $PackageFolder, found $($packages.Count)."
}

# The build id in the name tells the release phase whether the draft is still the one of this build
$packageName = "Uno-Calculator-$env:BUILD_BUILDID$($packages[0].Extension)"

$work = New-Item -ItemType Directory (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid()))
$zip = Join-Path $work 'msstore.zip'
Invoke-WebRequest 'https://github.com/microsoft/msstore-cli/releases/download/v0.4.5/MSStoreCLI-win-x64.zip' -OutFile $zip
if ((Get-FileHash $zip).Hash -ne 'a47aac4fc8e48ea7a46d9ac6e99988a881000eb9750ecdc9632b90cd05389060') {
	throw 'The Microsoft Store CLI download does not match its checksum.'
}
Expand-Archive $zip "$work/cli"
$msstore = (Get-ChildItem "$work/cli" -Recurse -Filter 'msstore.exe')[0].FullName

# Azure DevOps shows everything on stderr as an error
& $msstore reconfigure --output-stream stdout `
	--tenantId $env:PARTNER_CENTER_TENANT_ID `
	--sellerId $env:PARTNER_CENTER_SELLER_ID `
	--clientId $env:PARTNER_CENTER_CLIENT_ID `
	--clientSecret $env:PARTNER_CENTER_CLIENT_SECRET

if ($Phase -eq 'upload') {
	$package = Copy-Item $packages[0].FullName (Join-Path $work $packageName) -PassThru
	& $msstore publish $package.FullName --appId $env:MSSTORE_PRODUCT_ID --noCommit --replacePackages --output-stream stdout
	return
}

# Messages go to stderr here, so that stdout holds only the JSON
$submission = & $msstore submission get $env:MSSTORE_PRODUCT_ID --output-stream stderr | Out-String | ConvertFrom-Json
# A published package stays listed, as PendingDelete, in the draft that replaces it
$draftPackages = $submission.ApplicationPackages | Where-Object FileStatus -ne 'PendingDelete'
if ($draftPackages.FileName -notcontains $packageName) {
	throw "The draft in Partner Center does not contain $packageName. A newer build replaced it, so release that one instead."
}
& $msstore submission publish $env:MSSTORE_PRODUCT_ID --output-stream stdout
