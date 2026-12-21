中文 | [English](README.en.md)

# Muse Windows 客户端地区受限安装教程

## 快速结论

- 微软商店提示「此应用在你的地区不可用」时，依然可以正常安装并使用 Muse Windows 客户端。
- **最省事**：把 Windows 系统地区改为支持地区（如美国、日本、香港），重启微软商店直接安装，后续也能正常使用应用内更新。
- **不想改区**：直接从微软官方 CDN 下载源包手动安装，或配合本仓库的 `install.ps1` 按顺序安装。

> 本教程所有文件均来自微软官方交付服务器（`dl.delivery.mp.microsoft.com` / `tlu.dl.delivery.mp.microsoft.com`），不涉及任何第三方修改包或转存站。本仓库仅包含教程与安装辅助脚本，**不分发安装包**。

## 背景与包信息

Meta 于 2026 年 12 月 15 日在微软商店上架 Muse Windows 客户端（应用名「Muse from Meta」，发布者 Meta），仅在已开通的国家/地区提供。中国大陆以及欧盟、挪威、冰岛、列支敦士登、瑞士、科威特、阿曼、巴林均不在 Windows 版提供范围内。

- 商店产品 ID：`9PPFK9B2FP5M`
- 商店页面：https://apps.microsoft.com/detail/9PPFK9B2FP5M
- 包族名（PackageFamilyName）：`Facebook.Muse_8xx8rvfyw5nnt`
- 系统要求：Windows 10 版本 2004（19041）或更高 / Windows 11，x64 或 Arm64

## 方法一：改 Windows 系统地区（推荐）

改系统地区后可直接走微软商店安装，并且后续应用内更新也能正常完成，无需反复抓取源包。

1. 打开 **设置 → 时间和语言 → 语言和区域 → 国家或地区**（Windows 10 为 **设置 → 时间和语言 → 区域**）。
2. 将「国家或地区」改为支持地区，例如 **美国**、**日本** 或 **香港**（不要选欧盟国家、挪威、冰岛、列支敦士登、瑞士、科威特、阿曼、巴林，Windows 版未在这些地区提供）。
3. 完全关闭并重新打开微软商店，搜索「Muse from Meta」，确认发布者为 **Meta** 后点击获取并安装。
4. 注意：商店下载的可能是一个小安装器，按提示运行完成安装即可。

**注意事项**：
- **只改 Windows 系统地区，不要改微软账号资料里的国家/地区**。账号地区变更有冷却期，且账户余额、订阅与已购内容按地区计算；Muse 是免费应用，安装与更新均不涉及付款。
- 修改 Windows 系统地区不会影响系统显示语言、时区或输入法，安装或更新完成后随时可以改回原地区。

如果改区后仍被商店拦截，或你不想修改系统地区，请使用方法二。

## 方法二：源包直链手动安装（不改区方案）

微软商店应用的源包存放在微软 CDN 上，可通过产品 ID 获取官方临时直链手动安装。

### 第一步：查询直链

打开 https://store.rg-adguard.net/ （用于查询微软商店源包直链的工具，返回微软官方 CDN 地址）：

1. 请求类型选 **ProductId**
2. 输入 `9PPFK9B2FP5M`
3. Ring 选 **Retail**
4. 提交后会列出全部文件，只需关注以下两类：
   - 主安装包：`Facebook.Muse_<版本>_neutral_~_8xx8rvfyw5nnt.msixbundle`（约 212 MB）
   - 依赖包：`Microsoft.WindowsAppRuntime.2_<版本>_<架构>__8wekyb3d8bbwe.msix`（x64 约 48 MB，另有 arm64/x86，按本机 CPU 架构选择）
   - 其余 `.BlockMap` 文件不需要，忽略即可。

**注意**：CDN 直链带临时签名，通常约 1 小时过期（页面会标注 GMT 过期时间）。过期后重新查询即可生成新链接。

如需核验官方包信息，可直接访问微软商店目录接口（无需登录）：

```text
https://displaycatalog.mp.microsoft.com/v7.0/products/9PPFK9B2FP5M?market=US&languages=en-us
```

核对返回 JSON 中的 `PackageFamilyName` 为 `Facebook.Muse_8xx8rvfyw5nnt`、发布者为 Meta，避免误装仿冒应用（商店中曾出现名为「Muse AI」的仿冒应用）。

### 第二步：下载

下载主安装包 `.msixbundle` 和与本机架构一致的 `WindowsAppRuntime` 依赖包 `.msix`（绝大多数 PC 为 `x64`）。确认下载地址域名为 `dl.delivery.mp.microsoft.com` 或 `tlu.dl.delivery.mp.microsoft.com`。

### 第三步：安装

先装依赖包，再装主包。以下两种方式任选其一：

**方式 A：使用本仓库的 `install.ps1` 脚本（推荐）**

将下载好的主包、依赖包与 `install.ps1` 放在同一文件夹，在该文件夹打开 PowerShell 运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

脚本会自动按本机 CPU 架构匹配依赖包、校验两个文件的 Authenticode 数字签名（签名无效会立即停止），再按「先依赖、后主包」的顺序安装。

**方式 B：手动双击或 PowerShell 命令**

先双击安装依赖包，再双击安装主包；若双击报错，在包所在目录执行（以下为示例版本号，实际以查询结果为准）：

```powershell
Add-AppxPackage -Path .\Microsoft.WindowsAppRuntime.2_2.7.2.0_x64__8wekyb3d8bbwe.msix
Add-AppxPackage -Path .\Facebook.Muse_6.31.0.0_neutral_~_8xx8rvfyw5nnt.msixbundle
```

### 第四步：登录使用

安装完成后从开始菜单打开 Muse，登录 Meta 账号即可。客户端可将电脑配对为设备，经授权后可访问本机文件、日历、联系人等。

## 备选：winget 命令行

在 PowerShell 中运行：

```powershell
winget install --id 9PPFK9B2FP5M --source msstore
```

部分环境下可绕过微软商店界面的地区提示；若同样报地区错误，请使用上面的方法一或方法二。

## 常见问题

- **链接过期**：重新去 `store.rg-adguard.net` 查询生成新链接。
- **提示缺少依赖**：说明 `WindowsAppRuntime` 未安装或架构选错，下载并安装对应本机架构（x64/arm64）的依赖包后重试。
- **更新**：先用应用内自带的「检查更新」。实测结论（2026-12-17 至 2026-12-20）：检查更新环节不受地区拦截，可正常返回是否有新版；但下载与安装走的是微软商店通道，商店地区不支持时应用内更新完不成。解决办法是把 Windows 系统地区改到支持的地区（设置 → 时间和语言 → 语言和区域 → 国家或地区，例如美国），改完重启微软商店即可正常应用内更新，之后无需再抓源包。注意只改 Windows 系统地区，不要改微软账号资料里的国家/地区（账号地区变更有冷却期，且余额、订阅、已购内容按地区计算）；Muse 是免费应用，更新不涉及付款。系统语言、时区、输入法不受影响，地区随时可改回。不想改地区的，继续重复方法二抓取新版源包覆盖安装即可。
- **安全**：只从微软 CDN（`dl.delivery.mp.microsoft.com` / `tlu.dl.delivery.mp.microsoft.com`）下载，不要使用网盘或第三方下载站转存的所谓「完整包」，谨防仿冒与篡改。下载后可用页面提供的 SHA-1 校验文件完整性。

## 免责声明

本教程仅介绍获取微软官方商店包的技术方法，应用本身的服务可用性以 Meta 官方政策为准。请遵守所在地法律法规与服务条款。

## 反馈

欢迎在本仓库的 **Issues** 页面提交你在不同地区与 Windows 版本下的安装或更新实测结果（新建 Issue 时选择「地区实测反馈 / Region Test Feedback」模板即可），方便后续补充和修正教程。
