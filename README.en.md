[中文](README.md) | English

# Installing the Muse Windows Client in Unsupported Regions

When the Microsoft Store says "This product is not available in your region," you can install and run the Muse Windows client (Muse from Meta) using either method below.

| Method | Best for | Future updates |
| --- | --- | --- |
| [Method 1: Change Windows System Region](#method-1-change-windows-system-region-recommended) (Recommended) | Easiest setup via the Microsoft Store | In-app updates work normally |
| [Method 2: Manual Install via Official Microsoft CDN Packages](#method-2-manual-install-via-official-microsoft-cdn-packages) | Keeping your current system region, or if Store still blocks you | Re-download newer packages and install over the existing app |

> Every package referenced here comes directly from Microsoft's official delivery servers (`dl.delivery.mp.microsoft.com` / `tlu.dl.delivery.mp.microsoft.com`). This repository contains only the guide and helper script—**no installer packages are distributed here**.  
> Note: This guide only addresses Microsoft Store download and installation limits. Signing in to a Meta account and using Muse itself still depends on network access to Meta services and Meta's regional/account policies.

## Method 1: Change Windows System Region (Recommended)

Muse for Windows is offered in selected countries and regions (such as the United States, EU/EEA countries, Switzerland, United Kingdom, Japan, Hong Kong, and Singapore; it remains unavailable in mainland China, India, and several other markets, and rollout coverage changes over time). Switching your Windows system region lets you install Muse from the Microsoft Store and complete in-app updates normally.

1. Open **Settings → Time & language → Language & region → Country or region** (on Windows 10: **Settings → Time & Language → Region**).
2. Change **Country or region** to a supported market such as **United States**, **United Kingdom**, **Japan**, or **Hong Kong**.
3. Fully close and reopen the Microsoft Store (if it still shows unavailable, press `Win + R` and run `wsreset` to clear the Store cache), then open the official listing directly (avoids searching and accidentally installing lookalike apps such as "Muse AI"):
   - Microsoft Store app direct link: press `Win + R` and run `ms-windows-store://pdp/?productid=9PPFK9B2FP5M`, confirm the publisher is **Meta**, and click **Get**.
   - Web listing: open https://apps.microsoft.com/detail/9PPFK9B2FP5M (downloading from the web page typically gives a small `.exe` stub installer—run it to complete installation).

If you prefer the command line, you can also try `winget` in PowerShell (works after switching region, and occasionally bypasses Store UI prompts beforehand):

```powershell
winget install --id 9PPFK9B2FP5M --source msstore --accept-source-agreements --accept-package-agreements
```

**Important notes**:
- **Change only your Windows system region—do not change the country/region on your Microsoft account profile.** Changing Microsoft account region has a cooldown period, and account balances, subscriptions, and purchased content are region-bound. Muse is a free app and does not involve payment.
- Changing Windows system region does not affect your display language, time zone, or keyboard/input methods, and you can switch it back at any time.

If the Store still blocks the download or you prefer not to change your system region, use Method 2.

## Method 2: Manual Install via Official Microsoft CDN Packages

Microsoft Store app packages are hosted on Microsoft's CDN and can be fetched by Product ID for offline/manual installation.

### 1. Look Up and Download the Packages

Open https://store.rg-adguard.net/ (a lookup tool that returns official Microsoft CDN links):

1. Set the type dropdown to **ProductId**, enter `9PPFK9B2FP5M`, set the ring to **Retail**, and submit.
2. Download only the two packages below and verify the download host is `dl.delivery.mp.microsoft.com` or `tlu.dl.delivery.mp.microsoft.com`:
   - **Main package**: `Facebook.Muse_<version>_neutral_~_8xx8rvfyw5nnt.msixbundle` (~217 MB)
   - **Dependency**: `Microsoft.WindowsAppRuntime.2_<version>_<arch>__8wekyb3d8bbwe.msix` (~48 MB; choose `x64` for Intel/AMD PCs—check **Settings → System → About → System type** if unsure; optional if `WindowsAppRuntime.2 >= 2.5.1.0` is already installed or when updating. For Arm64 devices, if `store.rg-adguard.net` does not list an `arm64` runtime package, install the official `arm64` Windows App Runtime 2.x from Microsoft's [Windows App SDK downloads page](https://learn.microsoft.com/windows/apps/windows-app-sdk/downloads))
   - Ignore `.BlockMap` files; they are not needed for installation.

Download tips:
- CDN links are time-limited signed URLs that typically expire after about 1 hour (the GMT expiration timestamp is shown on the page). If a link expires, run the query again to generate fresh links.
- The returned CDN links are usually `http://`, which modern Chrome/Edge may silently block or flag as an insecure download. If clicking does nothing, right-click the link → **Save link as**, and choose **Keep** in the browser download bar if prompted.

### 2. Install (Dependency First, Then Main Package)

Choose either option below:

**Option A: Use `install.ps1` from this repository (recommended)**

1. Download [install.ps1](https://raw.githubusercontent.com/YOIMIYA66/muse-windows-install/main/install.ps1) (right-click the link → **Save link as** and confirm it saves as `install.ps1`, not an HTML page), and place it in the same folder as the two downloaded packages.
2. Type `powershell` in the folder's address bar and press Enter (or right-click → **Open in Terminal**), then run:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

The script checks your Windows build and CPU architecture, picks the newest matching packages by version, verifies their Microsoft signing chain (stopping immediately if verification fails), and installs the dependency before the main package (skipping the local dependency file automatically if a compatible `WindowsAppRuntime.2` is already installed).

**Option B: Double-click or run PowerShell manually**

Double-click the dependency `.msix` first, then the `.msixbundle`. If double-clicking does nothing (for example, on stripped Windows editions missing App Installer) or fails, run in PowerShell from the download folder (replace the filenames with the ones you downloaded):

```powershell
Add-AppxPackage -Path .\Microsoft.WindowsAppRuntime.2_<version>_<arch>__8wekyb3d8bbwe.msix
Add-AppxPackage -Path .\Facebook.Muse_<version>_neutral_~_8xx8rvfyw5nnt.msixbundle
```

### 3. Sign In

Open Muse from the Start menu and sign in with your Meta account. Once paired as a device and authorized, the client can access local files, calendar, contacts, and related data.

## Updating Muse

Verified behavior (Dec 17–20, 2026): the built-in **Check for updates** inside Muse is not region-blocked and accurately reports newer releases, but downloading and installing the update goes through the Microsoft Store channel:

- **Recommended**: Temporarily switch your Windows system region following [Method 1](#method-1-change-windows-system-region-recommended), restart the Microsoft Store, and run the in-app update. You can switch your region back afterward.
- **Without changing region**: Repeat [Method 2](#method-2-manual-install-via-official-microsoft-cdn-packages) with the newer main package to install over the existing app (no need to re-download `WindowsAppRuntime.2` if it is already installed; your sign-in state and settings are preserved—fully close Muse before updating).

## FAQ

- **Download link expired or incomplete file**: Query `store.rg-adguard.net` again to generate fresh links and re-download.
- **Missing dependency error (`0x80073CF3`)**: `WindowsAppRuntime` is missing or the wrong architecture was installed. Install the `.msix` matching your CPU (`x64` / `arm64`) and retry.
- **Resources currently in use (`0x80073D02`)**: Muse is still running in the background. Fully quit it from the system tray or Task Manager and retry (or pass `-ForceCloseApp` to `install.ps1`).
- **Security & integrity checks**: Download packages exclusively from Microsoft's CDN and avoid third-party download sites or cloud-drive re-uploads. `install.ps1` automatically verifies digital signatures; to manually verify the SHA-1 hash shown on the lookup page, run:
  ```powershell
  Get-FileHash .\<filename> -Algorithm SHA1
  ```

<details>
<summary>Use a local AI assistant to help install (optional, click to expand and copy)</summary>

```text
Please read README.en.md from https://github.com/YOIMIYA66/muse-windows-install, check my Windows build, CPU architecture, and current Windows system region, and ask whether I want Method 1 or Method 2 before making any changes.
Follow these rules strictly:
1. Obtain packages only from the Microsoft Store or Microsoft's official CDN (dl.delivery.mp.microsoft.com / tlu.dl.delivery.mp.microsoft.com). Never use third-party download sites or cloud re-uploads.
2. For Method 1, change only the Windows system region—never touch my Microsoft account profile region.
3. For Method 2, verify Authenticode signatures before installing and install the dependency before the main package. Pause and ask me whenever a step requires browser or Microsoft Store interaction.
```

</details>

## Package Reference & Verification

- App Name: Muse from Meta (Publisher: Meta)
- Store Product ID: `9PPFK9B2FP5M`
- Package Family Name: `Facebook.Muse_8xx8rvfyw5nnt`
- System Requirements: Windows 10 version 2004 (build 19041) or later / Windows 11, x64 or Arm64 (32-bit x86 is not supported)
- Public Display Catalog API (no sign-in required; useful for verifying `PackageFamilyName` and publisher):
  ```text
  https://displaycatalog.mp.microsoft.com/v7.0/products/9PPFK9B2FP5M?market=US&languages=en-us
  ```

## Disclaimer & Feedback

This guide only documents how to obtain official Microsoft Store packages. Service availability of Muse itself is subject to Meta's policies; please comply with applicable local laws and terms of service.

Last verified on 2026-12-29 (the Product ID and both installation methods remain generally applicable); this repository is in maintenance-only mode and will only be updated if official distribution or dependencies change significantly. Feel free to share regional or Windows build test results via [Issues](https://github.com/YOIMIYA66/muse-windows-install/issues/new/choose) using the **Region Test Feedback** template.
