<#
.SYNOPSIS
    Install the Muse Windows client from official Microsoft Store source
    packages downloaded into this folder (see README.md, Method 2).

.DESCRIPTION
    Checks Windows build and CPU architecture, selects the newest matching
    WindowsAppRuntime dependency and Muse .msixbundle by version, verifies
    Microsoft Authenticode signing chains on both packages, installs the
    dependency first and Muse second, and optionally launches Muse.

    Expected files in the same folder as this script:
      Facebook.Muse_<version>_neutral_~_8xx8rvfyw5nnt.msixbundle
      Microsoft.WindowsAppRuntime.2_<version>_<arch>__8wekyb3d8bbwe.msix (optional if >= 2.5.1.0 is already installed)

.PARAMETER Folder
    Directory containing the downloaded packages. Defaults to the folder
    containing this script.

.PARAMETER NoLaunch
    Skip the post-install prompt to launch Muse.

.PARAMETER ForceCloseApp
    Pass -ForceApplicationShutdown to Add-AppxPackage when updating a running
    Muse installation.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -ForceCloseApp -NoLaunch
#>
[CmdletBinding()]
param(
    [string]$Folder = $PSScriptRoot,
    [switch]$NoLaunch,
    [switch]$ForceCloseApp
)

$ErrorActionPreference = 'Stop'

function Get-PackageVersionFromName {
    param([string]$FileName)
    if ($FileName -match '_(\d+(?:\.\d+){1,3})_') {
        try { return [version]$Matches[1] } catch {}
    }
    return [version]'0.0.0.0'
}

if (-not $Folder) { $Folder = (Get-Location).Path }
if (-not (Test-Path -LiteralPath $Folder -PathType Container)) {
    Write-Host "[ERROR] Folder not found: $Folder" -ForegroundColor Red
    exit 1
}
$Folder = (Resolve-Path -LiteralPath $Folder).ProviderPath

# --- Check Windows build, region (informational), and CPU architecture ------
$osBuild = [System.Environment]::OSVersion.Version.Build
if ($osBuild -gt 0 -and $osBuild -lt 19041) {
    Write-Host "[ERROR] Windows build $osBuild is not supported. Muse requires Windows 10 version 2004 (build 19041) or later / Windows 11." -ForegroundColor Red
    exit 1
}
Write-Host "Windows build    : $osBuild"

try {
    $homeLoc = Get-WinHomeLocation
    if ($homeLoc -and $homeLoc.HomeLocation) {
        Write-Host "Windows region   : $($homeLoc.HomeLocation)"
    }
} catch {
    Write-Verbose "Could not detect Windows home location: $($_.Exception.Message)"
}

$rawArch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
$arch = switch ($rawArch) {
    'AMD64' { 'x64' }
    'ARM64' { 'arm64' }
    default {
        Write-Host "[ERROR] Unsupported CPU architecture: $rawArch. Muse requires 64-bit Windows 10 (2004+) or Windows 11 (x64 or Arm64)." -ForegroundColor Red
        exit 1
    }
}
Write-Host "CPU architecture : $arch"

# --- Locate packages (literal path, official publisher IDs, version order) --
$main = Get-ChildItem -LiteralPath $Folder -File -Filter 'Facebook.Muse_*_8xx8rvfyw5nnt.msixbundle' -ErrorAction SilentlyContinue |
    Sort-Object @{ Expression = { Get-PackageVersionFromName $_.Name }; Descending = $true }, @{ Expression = 'LastWriteTime'; Descending = $true } |
    Select-Object -First 1
if (-not $main) {
    Write-Host ""
    Write-Host "[ERROR] Muse main package (Facebook.Muse_*_8xx8rvfyw5nnt.msixbundle) not found in: $Folder" -ForegroundColor Red
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Open https://store.rg-adguard.net/ and query ProductId 9PPFK9B2FP5M (Ring: Retail)."
    Write-Host "  2. Download Facebook.Muse_<version>_neutral_~_8xx8rvfyw5nnt.msixbundle into this folder."
    Write-Host "  3. If a previous download link expired, re-run the query on store.rg-adguard.net to generate a fresh link."
    exit 1
}

$minRuntimeVersion = [version]'2.5.1.0'
$dep = Get-ChildItem -LiteralPath $Folder -File -Filter "Microsoft.WindowsAppRuntime.2_*_${arch}__8wekyb3d8bbwe.msix" -ErrorAction SilentlyContinue |
    Sort-Object @{ Expression = { Get-PackageVersionFromName $_.Name }; Descending = $true }, @{ Expression = 'LastWriteTime'; Descending = $true } |
    Select-Object -First 1
if (-not $dep) {
    $dep = Get-ChildItem -LiteralPath $Folder -File -Filter "Microsoft.WindowsAppRuntime.*_${arch}__8wekyb3d8bbwe.msix" -ErrorAction SilentlyContinue |
        Sort-Object @{ Expression = { Get-PackageVersionFromName $_.Name }; Descending = $true }, @{ Expression = 'LastWriteTime'; Descending = $true } |
        Select-Object -First 1
}

$installedDep = $null
if (-not $dep) {
    try {
        $installedDep = Get-AppxPackage -Name 'Microsoft.WindowsAppRuntime.2*' -ErrorAction SilentlyContinue |
            Where-Object {
                $pkgArch = if ($_.Architecture) { $_.Architecture.ToString().ToLowerInvariant() } else { '' }
                $pkgVer = [version]'0.0.0.0'
                try { $pkgVer = [version]$_.Version } catch {}
                ($pkgArch -eq $arch) -and ($pkgVer -ge $minRuntimeVersion)
            } |
            Sort-Object @{ Expression = { try { [version]$_.Version } catch { [version]'0.0.0.0' } }; Descending = $true } |
            Select-Object -First 1
    } catch {
        $installedDep = $null
    }
}

if (-not $dep -and -not $installedDep) {
    Write-Host ""
    Write-Host "[ERROR] WindowsAppRuntime 2 dependency for $arch not found locally or installed (>= $minRuntimeVersion)." -ForegroundColor Red
    Write-Host "Next steps:" -ForegroundColor Yellow
    if ($arch -eq 'arm64') {
        Write-Host "  1. Note: store.rg-adguard.net for 9PPFK9B2FP5M may not list an arm64 WindowsAppRuntime .msix."
        Write-Host "  2. Install the official arm64 Windows App Runtime 2.x from https://learn.microsoft.com/windows/apps/windows-app-sdk/downloads"
        Write-Host "  3. Re-run this script once Windows App Runtime 2.x is installed."
    } else {
        Write-Host "  1. Open https://store.rg-adguard.net/ and query ProductId 9PPFK9B2FP5M (Ring: Retail)."
        Write-Host "  2. Download the $arch dependency package (Microsoft.WindowsAppRuntime.2_<version>_${arch}__8wekyb3d8bbwe.msix) into this folder,"
        Write-Host "     or install Windows App Runtime 2.x from https://learn.microsoft.com/windows/apps/windows-app-sdk/downloads"
        Write-Host "  3. Re-run this script."
    }
    exit 1
}

Write-Host "Main package     : $($main.Name)"
if ($dep) {
    Write-Host "Dependency       : $($dep.Name)"
} else {
    Write-Host "Dependency       : Using installed Microsoft.WindowsAppRuntime.2 ($($installedDep.Version), $arch)"
}

# --- Verify Authenticode signatures and Microsoft signing chain -------------
$pkgChecks = @()
if ($dep) {
    $pkgChecks += @{ File = $dep; RequireMicrosoftSubject = $true }
}
$pkgChecks += @{ File = $main; RequireMicrosoftSubject = $false }

foreach ($item in $pkgChecks) {
    $pkg = $item.File
    $sig = Get-AuthenticodeSignature -LiteralPath $pkg.FullName
    $cert = $sig.SignerCertificate
    $sigOk = ($sig.Status -eq 'Valid') -and ($null -ne $cert) -and ($cert.Issuer -like '*Microsoft*')
    if ($sigOk -and $item.RequireMicrosoftSubject) {
        $sigOk = ($cert.Subject -like '*Microsoft Corporation*')
    }

    if (-not $sigOk) {
        $issuerText = if ($cert) { $cert.Issuer } else { 'none' }
        $subjectText = if ($cert) { $cert.Subject } else { 'none' }
        Write-Host ""
        Write-Host "[ERROR] Signature check FAILED for $($pkg.Name) (Status: $($sig.Status), Issuer: $issuerText, Subject: $subjectText)." -ForegroundColor Red
        Write-Host "STOP: Do NOT install this file. It may be corrupted, incomplete (e.g., an expired CDN link), or not signed by Microsoft Store." -ForegroundColor Red
        Write-Host "Next steps:" -ForegroundColor Yellow
        Write-Host "  1. Delete the invalid file."
        Write-Host "  2. Generate fresh official links at https://store.rg-adguard.net/ (ProductId: 9PPFK9B2FP5M, Ring: Retail)."
        Write-Host "  3. Download only from Microsoft CDN (dl.delivery.mp.microsoft.com / tlu.dl.delivery.mp.microsoft.com) and re-run."
        exit 1
    }
    Write-Host "Signature OK     : $($pkg.Name) ($($cert.Subject))"
}

# --- Install: dependency first (when provided), then main -------------------
Write-Host ""
if ($dep) {
    Write-Host "Installing WindowsAppRuntime dependency ($arch)..."
    try {
        Add-AppxPackage -Path $dep.FullName
    } catch {
        $depErr = $_.Exception.Message
        if ($depErr -match '0x80073D06|higher version.*already installed') {
            Write-Host "Dependency       : A newer or equal version of WindowsAppRuntime is already installed, skipping."
        } else {
            Write-Warning "Dependency install reported: $depErr"
            Write-Warning "Continuing - if Muse fails with a missing dependency error, download the latest $arch WindowsAppRuntime .msix and retry."
        }
    }
}

Write-Host "Installing Muse..."
$addParams = @{ Path = $main.FullName }
if ($ForceCloseApp) {
    $addParams['ForceApplicationShutdown'] = $true
}
try {
    Add-AppxPackage @addParams
} catch {
    $errMsg = $_.Exception.Message
    Write-Host ""
    Write-Host "[ERROR] Failed to install Muse: $errMsg" -ForegroundColor Red
    Write-Host "Next steps:" -ForegroundColor Yellow
    if ($errMsg -match '0x80073D06|higher version.*already installed') {
        Write-Host "  - A newer or equal version of Muse is already installed. Open Muse from the Start menu."
    } elseif ($errMsg -match '0x80073D02|resources it modifies are currently in use') {
        Write-Host "  - Muse is currently running in the background."
        Write-Host "  - Fully close Muse (system tray / Task Manager) and re-run, or re-run with -ForceCloseApp."
    } elseif ($errMsg -match '0x80073CF3|dependency|WindowsAppRuntime|framework') {
        Write-Host "  - Missing or incompatible dependency: install the $arch Microsoft.WindowsAppRuntime 2.x package (from store.rg-adguard.net for x64, or https://learn.microsoft.com/windows/apps/windows-app-sdk/downloads for x64/arm64) and retry."
    } elseif ($errMsg -match '0x80073CFD|sideload|policy') {
        Write-Host "  - Windows blocked sideloading this package. Check Settings -> System -> For developers (or enterprise policy)."
    } elseif ($errMsg -match '0x8007000B|0x80073CF0|corrupt|package could not be opened') {
        Write-Host "  - The downloaded file appears corrupted or incomplete (often caused by an expired CDN link)."
        Write-Host "  - Re-query https://store.rg-adguard.net/ (ProductId: 9PPFK9B2FP5M, Ring: Retail) and download the package again."
    } else {
        Write-Host "  - Verify you have the $arch Microsoft.WindowsAppRuntime dependency installed."
        Write-Host "  - If the download was interrupted or the link expired, re-query https://store.rg-adguard.net/ and re-download."
    }
    exit 1
}

# --- Verify install and offer to launch -------------------------------------
$installed = Get-AppxPackage -Name 'Facebook.Muse' | Select-Object -First 1
if ($installed) {
    Write-Host ""
    Write-Host "Done. Muse $($installed.Version) is installed." -ForegroundColor Green
    Write-Host "Tip: For future updates, switch Windows system region temporarily to update in-app, or re-run this script with a newer package."
    if ($NoLaunch -or [Console]::IsInputRedirected) {
        Write-Host "You can launch Muse anytime from the Start menu."
    } else {
        $answer = Read-Host "Launch Muse now? [Y/n]"
        if ([string]::IsNullOrWhiteSpace($answer) -or $answer -match '^(y|yes)$') {
            $familyName = if ($installed.PackageFamilyName) { $installed.PackageFamilyName } else { 'Facebook.Muse_8xx8rvfyw5nnt' }
            $appId = $null
            try {
                $manifest = Get-AppxPackageManifest -Package $installed.PackageFullName
                $apps = @($manifest.Package.Applications.Application)
                if ($apps.Count -gt 0 -and $apps[0].Id) {
                    $appId = $apps[0].Id
                }
            } catch {
                $appId = $null
            }
            if (-not $appId) { $appId = 'App' }

            try {
                Start-Process "shell:AppsFolder\$familyName!$appId"
                Write-Host "Launching Muse..."
            } catch {
                Write-Warning "Could not launch Muse automatically ($($_.Exception.Message)). Open Muse from the Start menu."
            }
        } else {
            Write-Host "You can launch Muse anytime from the Start menu."
        }
    }
} else {
    Write-Warning "Install finished without errors, but the Facebook.Muse package was not found afterwards. Check the output above or look for Muse in the Start menu."
}
