# Muse Windows 客户端地区受限安装教程

> 适用场景：微软商店提示「此应用在你的地区不可用」时，通过微软官方 CDN 直链下载源包手动安装。
> 本教程所有文件均来自微软官方交付服务器（`*.dl.delivery.mp.microsoft.com`），不涉及第三方修改包。
> 本仓库只包含教程和安装辅助脚本，**不分发任何安装包**；`.gitignore` 已排除 `*.msix` / `*.msixbundle`，请勿把下载的源包提交进来（既大又会过期）。

## 背景

Meta 于 2026 年 12 月 15 日在微软商店上架 Muse Windows 客户端（应用名「Muse from Meta」，发布者 Meta），仅在 Muse 已开通的国家/地区提供。中国大陆不在开通名单内，商店会提示地区不支持。官方没有提供独立安装包下载，但商店应用的源包本就存放在微软 CDN 上，可以通过商店产品 ID 查询到直链。

- 商店产品 ID：`9PPFK9B2FP5M`
- 商店页面：https://apps.microsoft.com/detail/9PPFK9B2FP5M
- 包名（PackageFamilyName）：`Facebook.Muse_8xx8rvfyw5nnt`
- 系统要求：Windows 10 版本 2004（19041）或更高 / Windows 11，x64 或 Arm64

## 方法一：改区域（最简单，先试这个）

1. 打开「设置 → 时间和语言 → 区域」，把国家/地区改成香港或美国。
2. 重启微软商店，搜索「Muse from Meta」，确认发布者是 Meta 后点击获取。
3. 注意：商店下载的是一个小安装器，需要手动运行它才算安装完成。

如果改区域无效（部分账号会被商店按账号地区拦截），用方法二。

## 方法二：winget 命令行

在 PowerShell 中运行：

```powershell
winget install --id 9PPFK9B2FP5M --source msstore
```

有时能绕过商店界面的地区提示；若仍报地区错误，用方法三。

## 方法三：源包直链手动安装（最可靠）

### 第一步：查询直链

打开 https://store.rg-adguard.net/ （一个查询微软商店包直链的工具站，返回的是微软官方 CDN 链接）：

1. 请求类型选 **ProductId**
2. 输入 `9PPFK9B2FP5M`
3. Ring 选 **Retail**
4. 提交后会列出全部文件，包含：
   - 主安装包：`Facebook.Muse_<版本>_neutral_~_8xx8rvfyw5nnt.msixbundle`（约 212 MB）
   - 依赖包：`Microsoft.WindowsAppRuntime.2_<版本>_<架构>__8wekyb3d8bbwe.msix`（x64 约 48 MB，另有 arm64/x86 版本，按自己 CPU 架构选）
   - 若干 `.BlockMap` 文件（安装不需要，忽略）

**注意**：直链是临时签名链接，通常 1 小时左右过期（页面会标注过期时间，GMT）。过期后重新查询即可生成新链接。

也可以用微软商店目录接口验证包信息（无需登录）：

```
https://displaycatalog.mp.microsoft.com/v7.0/products/9PPFK9B2FP5M?market=US&languages=en-us
```

返回 JSON 中可核对 `PackageFamilyName` 为 `Facebook.Muse_8xx8rvfyw5nnt`、发布者为 Meta，确保不是仿冒应用（商店里曾出现过仿冒的「Muse AI」）。

### 第二步：下载

下载主安装包 `.msixbundle` 和与你架构匹配的 WindowsAppRuntime 依赖包 `.msix`（绝大多数电脑选 x64）。

### 第三步：安装

先装依赖包，再装主包。双击即可；若双击报错，用 PowerShell：

```powershell
Add-AppxPackage -Path .\Microsoft.WindowsAppRuntime.2_2.7.2.0_x64__8wekyb3d8bbwe.msix
Add-AppxPackage -Path .\Facebook.Muse_6.31.0.0_neutral_~_8xx8rvfyw5nnt.msixbundle
```

（版本号以查询结果为准。）

也可以用本仓库的辅助脚本自动按顺序安装：把下载好的主包和依赖包与 `install.ps1` 放在同一文件夹，在该文件夹打开 PowerShell 运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

脚本会按你的 CPU 架构挑选依赖包、校验两个包的数字签名状态，再先装依赖、后装主包。签名校验不通过时脚本会停下，不会继续安装。

### 第四步：登录使用

安装完成后从开始菜单打开 Muse，登录你的 Meta 账号即可。客户端可将电脑配对为设备，经授权后能访问本机文件、日历、联系人等。

## 常见问题

- **链接过期**：重新去 rg-adguard 查询生成新链接。
- **提示缺少依赖**：说明 WindowsAppRuntime 没装或架构选错，装对应架构的依赖包后重试。
- **更新**：先用应用内自带的「检查更新」。实测结论（2026-12-17 至 2026-12-20）：检查更新环节不受地区拦截，可正常返回是否有新版；但下载与安装走的是微软商店通道，商店地区不支持时应用内更新完不成。解决办法是把 Windows 系统地区改到支持的地区（设置 → 时间和语言 → 语言和区域 → 国家或地区，例如美国），改完重启微软商店即可正常应用内更新，之后无需再抓源包。注意只改 Windows 系统地区，不要改微软账号资料里的国家/地区（账号地区变更有冷却期，且余额、订阅、已购内容按地区计算）；Muse 是免费应用，更新不涉及付款。系统语言、时区、输入法不受影响，地区随时可改回。不想改地区的，继续重复方法三抓取新版源包覆盖安装即可。
- **安全**：只从微软 CDN（`dl.delivery.mp.microsoft.com` / `tlu.dl.delivery.mp.microsoft.com`）下载，不要使用网盘、下载站转存的所谓「完整包」，谨防仿冒与篡改。下载后可用页面提供的 SHA-1 校验文件完整性。

## 免责声明

本教程仅介绍获取微软官方商店包的技术方法，应用本身的服务可用性以 Meta 官方政策为准。请遵守所在地法律法规与服务条款。
