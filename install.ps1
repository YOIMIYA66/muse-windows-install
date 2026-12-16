<#
.SYNOPSIS
    Install the Muse Windows client from Microsoft Store source packages
    downloaded into this folder (see README.md, method 3).

.DESCRIPTION
    Picks the WindowsAppRuntime dependency matching your CPU architecture,
    verifies the Authenticode signature of both packages, then installs the
    dependency first and the Muse .msixbundle second.

    Expected files in the same folder as this script:
      Facebook.Muse_<version>_neutral_~_8xx8rvfyw5nnt.msixbundle
      Microsoft.WindowsAppRuntime.2_<version>_<arch>__8wekyb3d8bbwe.msix

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1
#>
[CmdletBinding()]
param(
    [string]$Folder = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'

if (-not $Folder) { $Folder = (Get-Location).Path }

# --- Detect architecture ---------------------------------------------------
$arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    'AMD64' { 'x64' }
    'ARM64' { 'arm64' }
    'x86'   { 'x86' }
    default { throw "Unsupported CPU architecture: $env:PROCESSOR_ARCHITECTURE" }
}
Write-Host "CPU architecture: $arch"

# --- Locate packages --------------------------------------------------------
$main = Get-ChildItem -Path $Folder -Filter 'Facebook.Muse_*.msixbundle' |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $main) {
    throw "Muse main package (Facebook.Muse_*.msixbundle) not found in $Folder. Download it first - see README.md."
}

$dep = Get-ChildItem -Path $Folder -Filter "Microsoft.WindowsAppRuntime.*_${arch}__*.msix" |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $dep) {
    throw "WindowsAppRuntime dependency for $arch not found in $Folder. Download the $arch .msix - see README.md."
}

Write-Host "Main package : $($main.Name)"
Write-Host "Dependency   : $($dep.Name)"

# --- Verify signatures ------------------------------------------------------
foreach ($pkg in @($dep, $main)) {
    $sig = Get-AuthenticodeSignature -FilePath $pkg.FullName
    if ($sig.Status -ne 'Valid') {
        throw "Signature check failed for $($pkg.Name): $($sig.Status). Do not install this file; re-download it from the Microsoft CDN."
    }
    Write-Host "Signature OK : $($pkg.Name) ($($sig.SignerCertificate.Subject))"
}

# --- Install: dependency first, then main ----------------------------------
Write-Host "Installing dependency..."
try {
    Add-AppxPackage -Path $dep.FullName
} catch {
    # A newer/equal runtime may already be present; that is fine.
    Write-Warning "Dependency install reported: $($_.Exception.Message)"
    Write-Warning "Continuing - if the main package then fails, check the runtime version."
}

Write-Host "Installing Muse..."
Add-AppxPackage -Path $main.FullName

$installed = Get-AppxPackage -Name 'Facebook.Muse' | Select-Object -First 1
if ($installed) {
    Write-Host ""
    Write-Host "Done. Muse $($installed.Version) installed. Launch it from the Start menu."
} else {
    Write-Warning "Install finished but the package was not found afterwards. Check the messages above."
}
