[中文](README.md) | English

# Installing the Muse Windows Client in Unsupported Regions

## Quick Summary

- Even if the Microsoft Store says "This product is not available in your region," you can still install and run the Muse Windows client.
- **Easiest option**: Change your **Windows system region** to a supported country/region (such as the United States, Japan, or Hong Kong), restart the Microsoft Store, install Muse directly, and keep using in-app updates afterward.
- **Without changing region**: Download the signed source packages directly from Microsoft's official CDN and install them manually (or with `install.ps1` in this repository).

> Every package referenced in this guide comes directly from Microsoft's official delivery servers (`dl.delivery.mp.microsoft.com` / `tlu.dl.delivery.mp.microsoft.com`). Do not use third-party download sites or repacked installers. This repository contains only the guide and helper script—**no installer packages are distributed here**.

## Background & Package Details

Meta released the Muse Windows client ("Muse from Meta", publisher: Meta) on the Microsoft Store on December 15, 2026, limited to supported countries and regions. The Windows client is **not offered** in mainland China, the European Union (EU), Norway, Iceland, Liechtenstein, Switzerland, Kuwait, Oman, or Bahrain.

- Store Product ID: `9PPFK9B2FP5M`
- Store Page: https://apps.microsoft.com/detail/9PPFK9B2FP5M
- Package Family Name: `Facebook.Muse_8xx8rvfyw5nnt`
- System Requirements: Windows 10 version 2004 (build 19041) or later / Windows 11, x64 or Arm64

## Method 1: Change Windows System Region (Recommended)

Switching your Windows system region lets you install Muse straight from the Microsoft Store and allows in-app updates to complete normally, so you will not need to fetch source packages again later.

1. Open **Settings → Time & language → Language & region → Country or region** (on Windows 10: **Settings → Time & Language → Region**).
2. Change **Country or region** to a supported region such as **United States**, **Japan**, or **Hong Kong**. Avoid EU member states, Norway, Iceland, Liechtenstein, Switzerland, Kuwait, Oman, and Bahrain, as the Windows client is not offered there.
3. Fully close and reopen the Microsoft Store, search for **Muse from Meta**, verify the publisher is **Meta**, and install it.
4. Note: The Store may download a lightweight installer stub—run it to complete installation.

**Important notes**:
- **Change only your Windows system region—do not change the country/region on your Microsoft account profile.** Changing Microsoft account region has a cooldown period, and account balances, subscriptions, and purchased content are region-bound. Muse is a free app and does not involve payment.
- Changing Windows system region does not affect your display language, time zone, or keyboard/input methods, and you can switch it back at any time.

If the Store still blocks the download or you prefer not to change your system region, use Method 2.

## Method 2: Manual Install via Official Microsoft CDN Packages

Microsoft Store app packages are hosted on Microsoft's CDN and can be retrieved by Product ID for offline/manual installation.

### Step 1: Look Up Direct CDN Links

Open https://store.rg-adguard.net/ (a lookup tool that returns official Microsoft CDN links):

1. Set the type dropdown to **ProductId**
2. Enter `9PPFK9B2FP5M`
3. Set the ring to **Retail**
4. Submit to list all available files. You only need two packages:
   - Main package: `Facebook.Muse_<version>_neutral_~_8xx8rvfyw5nnt.msixbundle` (~212 MB)
   - Dependency: `Microsoft.WindowsAppRuntime.2_<version>_<arch>__8wekyb3d8bbwe.msix` (~48 MB for x64; arm64 and x86 are also listed—pick the one matching your CPU architecture)
   - Ignore `.BlockMap` files; they are not needed for installation.

**Note**: CDN links are time-limited signed URLs that typically expire after about 1 hour (the GMT expiration timestamp is shown on the page). If a link expires, run the query again to generate a fresh link.

You can also verify the official package metadata directly via Microsoft's public Display Catalog API (no sign-in required):

```text
https://displaycatalog.mp.microsoft.com/v7.0/products/9PPFK9B2FP5M?market=US&languages=en-us
```

Confirm that `PackageFamilyName` is `Facebook.Muse_8xx8rvfyw5nnt` and the publisher is Meta to avoid lookalike apps (such as "Muse AI").

### Step 2: Download

Download the main `.msixbundle` and the `WindowsAppRuntime` `.msix` matching your CPU architecture (`x64` for most PCs, `arm64` for Arm devices). Verify that the download host is `dl.delivery.mp.microsoft.com` or `tlu.dl.delivery.mp.microsoft.com`.

### Step 3: Install

Install the dependency first, then the main package. Choose either option below:

**Option A: Use `install.ps1` from this repository (recommended)**

Place both downloaded packages and `install.ps1` in the same folder, open PowerShell in that folder, and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

The script detects your CPU architecture, picks the matching dependency, verifies Authenticode signatures on both packages (stopping immediately if a signature is invalid), and installs the dependency before the main package.

**Option B: Double-click or run PowerShell manually**

Double-click the dependency `.msix` first, then the `.msixbundle`. If double-clicking fails, run in PowerShell from the download folder (example filenames—replace versions with the ones you downloaded):

```powershell
Add-AppxPackage -Path .\Microsoft.WindowsAppRuntime.2_2.7.2.0_x64__8wekyb3d8bbwe.msix
Add-AppxPackage -Path .\Facebook.Muse_6.31.0.0_neutral_~_8xx8rvfyw5nnt.msixbundle
```

### Step 4: Sign In

Open Muse from the Start menu and sign in with your Meta account. Once paired as a device and authorized, the client can access local files, calendar, contacts, and related data.

## Alternative: winget CLI

Run in PowerShell:

```powershell
winget install --id 9PPFK9B2FP5M --source msstore
```

This occasionally bypasses Store UI region blocks. If it still reports a region restriction, use Method 1 or Method 2 above.

## FAQ

- **Download link expired**: Query `store.rg-adguard.net` again to generate new temporary links.
- **Missing dependency error**: `WindowsAppRuntime` is not installed or the wrong architecture was downloaded. Install the dependency matching your CPU (`x64` / `arm64`) and retry.
- **Updating Muse**: Start with the built-in **Check for updates** inside the app. Verified behavior (Dec 17–20, 2026): the update check itself is not region-blocked and accurately reports whether a newer version is available, but downloading and installing the update goes through the Microsoft Store channel and fails if your Store region is unsupported. Changing your Windows system region to a supported region (**Settings → Time & language → Language & region → Country or region**, e.g., United States) and restarting the Microsoft Store allows in-app updates to complete normally—no need to fetch source packages again. Change only the Windows system region, not your Microsoft account profile region (account region changes have a cooldown and affect balances, subscriptions, and purchases; Muse is free and involves no payment). Your display language, time zone, and input methods are unaffected, and you can switch the region back anytime. If you prefer not to change regions, repeat Method 2 with the newer package to update over the existing install.
- **Security**: Download packages exclusively from Microsoft's CDN (`dl.delivery.mp.microsoft.com` / `tlu.dl.delivery.mp.microsoft.com`). Never use third-party download sites or cloud-drive re-uploads. You can also verify file integrity against the SHA-1 hash shown on the lookup page.

## Disclaimer

This guide only documents how to obtain official Microsoft Store packages. Service availability of Muse itself is subject to Meta's policies. Please comply with applicable local laws and terms of service.

## Feedback

If you tried installing or updating Muse from another country/region or Windows build, feel free to share your result on this repository's **Issues** tab (choose the **Region Test Feedback** template) so this guide stays accurate.
