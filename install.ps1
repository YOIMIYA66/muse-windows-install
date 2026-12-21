<#
.SYNOPSIS
    Install the Muse Windows client from Microsoft Store source packages
    downloaded into this folder (see README.md, method 2).

.DESCRIPTION
    Checks your current Windows system region, picks the WindowsAppRuntime
    dependency matching your CPU architecture, verifies Authenticode
    signatures on both packages, installs the dependency first and the Muse
    .msixbundle second, and optionally launches Muse.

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

# --- Check Windows system region (informational only) -----------------------
$unsupportedIso = @(
    'CN',
    # EU 27
    'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', 'HU', 'IE',
    'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK', 'SI', 'ES', 'SE',
    # Non-EU EEA, Switzerland, and Gulf exclusions
    'NO', 'IS', 'LI', 'CH', 'KW', 'OM', 'BH'
)

try {
    $homeLoc = Get-WinHomeLocation
    $isoCode = $null
    if ($homeLoc -and $homeLoc.GeoId) {
        foreach ($culture in [System.Globalization.CultureInfo]::GetCultures([System.Globalization.CultureTypes]::SpecificCultures)) {
            try {
                $region = New-Object System.Globalization.RegionInfo($culture.Name)
                if ($region.GeoId -eq $homeLoc.GeoId) {
                    $isoCode = $region.TwoLetterISORegionName
                    break
                }
            } catch {
                continue
            }
        }
        if (-not $isoCode -and $homeLoc.GeoId -eq 45) {
            $isoCode = 'CN'
        }
    }

    if ($homeLoc) {
        $regionLabel = if ($isoCode) { "$($homeLoc.HomeLocation) ($isoCode)" } else { "$($homeLoc.HomeLocation) (GeoId $($homeLoc.GeoId))" }
        Write-Host "Windows region   : $regionLabel"
    }

    if ($isoCode -and ($unsupportedIso -contains $isoCode)) {
        Write-Warning "Your current Windows system region ($regionLabel) is not supported for Muse on the Microsoft Store."
        Write-Host "Tip: To install directly from Microsoft Store and enable in-app updates, change ONLY your Windows system region" -ForegroundColor Yellow
        Write-Host "     (Settings -> Time & language -> Language & region -> Country or region, e.g., United States; do NOT change your Microsoft account region)." -ForegroundColor Yellow
        Write-Host "     Continuing with local source-package installation..." -ForegroundColor Yellow
        Write-Host ""
    }
} catch {
    Write-Verbose "Could not detect Windows home location: $($_.Exception.Message)"
}

# --- Detect architecture ----------------------------------------------------
$arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    'AMD64' { 'x64' }
    'ARM64' { 'arm64' }
    'x86'   { 'x86' }
    default {
        Write-Error "Unsupported CPU architecture: $env:PROCESSOR_ARCHITECTURE. Muse requires Windows 10 (2004+) or Windows 11 on x64 or arm64."
        exit 1
    }
}
Write-Host "CPU architecture : $arch"

# --- Locate packages --------------------------------------------------------
$main = Get-ChildItem -Path $Folder -Filter 'Facebook.Muse_*.msixbundle' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $main) {
    Write-Host ""
    Write-Host "[ERROR] Muse main package (Facebook.Muse_*.msixbundle) not found in: $Folder" -ForegroundColor Red
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Open https://store.rg-adguard.net/ and query ProductId 9PPFK9B2FP5M (Ring: Retail)."
    Write-Host "  2. Download Facebook.Muse_<version>_neutral_~_8xx8rvfyw5nnt.msixbundle into this folder."
    Write-Host "  3. If a previous download link expired, re-run the query on store.rg-adguard.net to generate a fresh link."
    exit 1
}

$dep = Get-ChildItem -Path $Folder -Filter "Microsoft.WindowsAppRuntime.*_${arch}__*.msix" -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $dep) {
    Write-Host ""
    Write-Host "[ERROR] WindowsAppRuntime dependency for $arch (Microsoft.WindowsAppRuntime.*_${arch}__*.msix) not found in: $Folder" -ForegroundColor Red
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Open https://store.rg-adguard.net/ and query ProductId 9PPFK9B2FP5M (Ring: Retail)."
    Write-Host "  2. Download the $arch dependency package (Microsoft.WindowsAppRuntime.2_<version>_${arch}__8wekyb3d8bbwe.msix) into this folder."
    Write-Host "  3. Re-run this script once both files are in the same folder."
    exit 1
}

Write-Host "Main package     : $($main.Name)"
Write-Host "Dependency       : $($dep.Name)"

# --- Verify signatures ------------------------------------------------------
foreach ($pkg in @($dep, $main)) {
    $sig = Get-AuthenticodeSignature -FilePath $pkg.FullName
    if ($sig.Status -ne 'Valid') {
        Write-Host ""
        Write-Host "[ERROR] Authenticode signature check FAILED for $($pkg.Name) (Status: $($sig.Status))." -ForegroundColor Red
        Write-Host "STOP: Do NOT install this file. It may be corrupted, incomplete (e.g., an expired CDN link), or tampered with." -ForegroundColor Red
        Write-Host "Next steps:" -ForegroundColor Yellow
        Write-Host "  1. Delete the invalid file."
        Write-Host "  2. Generate fresh official links at https://store.rg-adguard.net/ (ProductId: 9PPFK9B2FP5M, Ring: Retail)."
        Write-Host "  3. Download only from Microsoft CDN (dl.delivery.mp.microsoft.com / tlu.dl.delivery.mp.microsoft.com) and re-run."
        exit 1
    }
    Write-Host "Signature OK     : $($pkg.Name) ($($sig.SignerCertificate.Subject))"
}

# --- Install: dependency first, then main -----------------------------------
Write-Host ""
Write-Host "Installing WindowsAppRuntime dependency ($arch)..."
try {
    Add-AppxPackage -Path $dep.FullName
} catch {
    # A newer or equal runtime may already be present; continue and verify on main install.
    Write-Warning "Dependency install reported: $($_.Exception.Message)"
    Write-Warning "Continuing - if the main package fails with a missing dependency error, download the latest $arch WindowsAppRuntime .msix and retry."
}

Write-Host "Installing Muse..."
try {
    Add-AppxPackage -Path $main.FullName
} catch {
    $errMsg = $_.Exception.Message
    Write-Host ""
    Write-Host "[ERROR] Failed to install Muse: $errMsg" -ForegroundColor Red
    Write-Host "Next steps:" -ForegroundColor Yellow
    if ($errMsg -match '0x80073CF3|dependency|WindowsAppRuntime|framework') {
        Write-Host "  - Missing or incompatible dependency: download the $arch Microsoft.WindowsAppRuntime .msix from store.rg-adguard.net and install it first."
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
} else {
    Write-Warning "Install finished without errors, but the Facebook.Muse package was not found afterwards. Check the output above or look for Muse in the Start menu."
}
