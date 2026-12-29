中文 | [English](README.en.md)

# Muse Windows 客户端地区受限安装教程

当微软商店提示「此应用在你的地区不可用」时，可通过以下两种方式安装并使用 Muse Windows 客户端（Muse from Meta）。

| 方案 | 适用情况 | 后续更新 |
| --- | --- | --- |
| [方法一：改 Windows 系统地区](#方法一改-windows-系统地区推荐)（推荐） | 最省事，走微软商店官方安装 | 可直接应用内更新 |
| [方法二：源包直链手动安装](#方法二源包直链手动安装不改区方案) | 不想改区，或改区后仍被拦截 | 需重新下载新版源包覆盖安装 |

> 所有安装包均直接来自微软官方交付服务器（`dl.delivery.mp.microsoft.com` / `tlu.dl.delivery.mp.microsoft.com`）。本仓库仅提供教程与安装辅助脚本，**不分发任何安装包**。  
> 注意：本教程仅解决微软商店的下载与安装限制；登录 Meta 账号及使用 Muse 服务本身仍需网络可访问 Meta 服务，并受 Meta 账号与地区政策限制。

## 方法一：改 Windows 系统地区（推荐）

Muse 仅在部分国家/地区提供（如美国、欧盟国家、英国、香港、日本、新加坡等；中国大陆、印度及部分其他地区暂未开放，支持范围随官方推进动态调整）。临时切换 Windows 系统地区后，可直接通过微软商店安装并正常完成后续应用内更新。

1. 打开 **设置 → 时间和语言 → 语言和区域 → 国家或地区**（Windows 10 为 **设置 → 时间和语言 → 区域**）。
2. 将「国家或地区」改为已支持地区，例如 **美国**、**香港** 或 **日本**。
3. 完全关闭并重新打开微软商店（若仍提示不可用，可按 `Win + R` 运行 `wsreset` 清空商店缓存），直接打开官方商店页面获取并安装（无需手动搜索，可避免误装「Muse AI」等仿冒应用）：
   - 商店客户端直达：按 `Win + R` 运行 `ms-windows-store://pdp/?productid=9PPFK9B2FP5M`，确认发布者为 **Meta** 后点击「获取」直接安装。
   - 网页入口：打开 https://apps.microsoft.com/detail/9PPFK9B2FP5M （网页下载通常会先得到一个小安装器 `.exe`，运行即可完成安装）。

如果习惯命令行，也可以在 PowerShell 中尝试（改区后可直接安装，部分环境下未改区也能绕过界面提示）：

```powershell
winget install --id 9PPFK9B2FP5M --source msstore --accept-source-agreements --accept-package-agreements
```

**注意事项**：
- **只改 Windows 系统地区，不要改微软账号资料里的国家/地区**。账号地区变更有冷却期，且账户余额、订阅与已购内容按地区计算；Muse 是免费应用，安装与更新均不涉及付款。
- 修改 Windows 系统地区不会影响系统显示语言、时区或输入法，安装或更新完成后随时可改回原地区。

如果改区后仍被商店拦截，或不想修改系统地区，请使用方法二。

## 方法二：源包直链手动安装（不改区方案）

微软商店应用的源包存放在微软 CDN 上，可通过产品 ID 获取官方临时直链手动安装。

### 1. 查询并下载源包

打开 https://store.rg-adguard.net/ （用于查询微软商店源包直链的工具站，返回微软官方 CDN 地址）：

1. 请求类型选 **ProductId**，输入 `9PPFK9B2FP5M`，Ring 选 **Retail** 后提交。
2. 只需下载以下两个文件，确认下载地址域名为 `dl.delivery.mp.microsoft.com` 或 `tlu.dl.delivery.mp.microsoft.com`：
   - **主安装包**：`Facebook.Muse_<版本>_neutral_~_8xx8rvfyw5nnt.msixbundle`（约 217 MB）
   - **依赖包**：`Microsoft.WindowsAppRuntime.2_<版本>_<架构>__8wekyb3d8bbwe.msix`（约 48 MB，Intel / AMD 处理器选 `x64`，可在「设置 → 系统 → 系统信息 → 系统类型」确认；若系统已装 `WindowsAppRuntime.2 >= 2.5.1.0` 或仅是覆盖更新可省略。Arm64 设备如列表中未提供 `arm64` 依赖包，可从微软官方 [Windows App SDK 下载页](https://learn.microsoft.com/windows/apps/windows-app-sdk/downloads) 安装 `arm64` 版 Windows App Runtime 2.x）
   - 其余 `.BlockMap` 文件不需要，忽略即可。

下载提示：
- CDN 直链带临时签名，通常约 1 小时过期（页面会标注 GMT 过期时间），过期后重新查询即可。
- 返回的直链通常是 `http://`，新版 Chrome / Edge 可能静默拦截或提示「不安全下载」；如点击无反应，请右键链接「另存为」，被拦截时在下载栏选择「保留」。

### 2. 安装（先依赖，后主包）

以下两种方式任选其一：

**方式 A：使用本仓库的 `install.ps1` 脚本（推荐）**

1. 下载 [install.ps1](https://raw.githubusercontent.com/YOIMIYA66/muse-windows-install/main/install.ps1)（右键链接 →「另存为」，确保保存为 `install.ps1` 而不是网页文件），与上面下载的两个安装包放在同一文件夹。
2. 在该文件夹地址栏输入 `powershell` 回车（或右键 →「在终端中打开」），运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

脚本会检查系统版本与 CPU 架构、按版本号挑选最新安装包、校验微软数字签名链（签名异常会立即停止），再按「先依赖、后主包」的顺序安装（若系统已安装满足要求的 `WindowsAppRuntime.2`，无需重复放置依赖包）。

**方式 B：手动双击或 PowerShell 命令**

先双击安装依赖包 `.msix`，再双击安装主包 `.msixbundle`。若双击无反应（如精简版系统未安装「应用安装程序」）或报错，在安装包所在目录运行（将文件名替换为实际下载的文件名）：

```powershell
Add-AppxPackage -Path .\Microsoft.WindowsAppRuntime.2_<版本>_<架构>__8wekyb3d8bbwe.msix
Add-AppxPackage -Path .\Facebook.Muse_<版本>_neutral_~_8xx8rvfyw5nnt.msixbundle
```

### 3. 登录使用

安装完成后从开始菜单打开 Muse 并登录 Meta 账号。客户端可将电脑配对为设备，经授权后可访问本机文件、日历、联系人等。

## 后续更新

实测（2026-12-17 至 2026-12-20）应用内自带的「检查更新」不受地区拦截，可正常提示是否有新版本，但下载与安装走微软商店通道：

- **推荐**：按 [方法一](#方法一改-windows-系统地区推荐) 将 Windows 系统地区临时改为已支持地区，重启微软商店后再点应用内更新，即可直接完成，更新后可改回原地区。
- **不改区**：重新按 [方法二](#方法二源包直链手动安装不改区方案) 下载新版主包覆盖安装即可（系统已有 `WindowsAppRuntime.2` 时无需重复下载依赖包，会保留现有登录状态与配置；若 Muse 正在运行，请先完全退出后再安装）。

## 常见问题

- **链接过期或文件不完整**：重新去 `store.rg-adguard.net` 查询生成新直链并重新下载。
- **提示缺少依赖（`0x80073CF3`）**：说明 `WindowsAppRuntime` 未安装或 CPU 架构选错，下载对应本机架构（`x64` / `arm64`）的依赖包安装后重试。
- **覆盖更新提示资源被占用（`0x80073D02`）**：Muse 仍在后台运行，请从任务栏托盘或任务管理器完全退出后重试（或给脚本加 `-ForceCloseApp` 参数）。
- **安全与完整性校验**：只从微软 CDN 下载，不要使用网盘或第三方下载站转存的所谓「完整包」。使用 `install.ps1` 会自动校验证书签名；如需手动核对页面提供的 SHA-1，可在 PowerShell 中运行：
  ```powershell
  Get-FileHash .\<文件名> -Algorithm SHA1
  ```

<details>
<summary>使用本机 AI 助手协助安装（可选，点击展开复制）</summary>

```text
请先阅读 https://github.com/YOIMIYA66/muse-windows-install 的 README.md，检查我当前电脑的 Windows 版本、CPU 架构和系统地区，然后先询问我选择方法一还是方法二再执行。
严格遵守以下要求：
1. 只通过微软商店或微软官方 CDN（dl.delivery.mp.microsoft.com / tlu.dl.delivery.mp.microsoft.com）获取安装包，绝不使用第三方下载站或网盘。
2. 如果走方法一，只允许修改 Windows 系统地区，不要触碰微软账号地区设置。
3. 如果走方法二，安装前必须通过数字签名校验，并先装依赖包再装主包；遇到需要我手动打开浏览器或商店完成的步骤直接停下来提示我。
```

</details>

## 包信息与核验参考

- 应用名称：Muse from Meta（发布者：Meta）
- 商店产品 ID：`9PPFK9B2FP5M`
- 包族名（PackageFamilyName）：`Facebook.Muse_8xx8rvfyw5nnt`
- 系统要求：Windows 10 版本 2004（Build 19041）或更高 / Windows 11，x64 或 Arm64（不支持 32 位 x86）
- 微软商店目录接口（无需登录，可用于核对 `PackageFamilyName` 与发布者）：
  ```text
  https://displaycatalog.mp.microsoft.com/v7.0/products/9PPFK9B2FP5M?market=US&languages=en-us
  ```

## 免责声明与反馈

本教程仅介绍获取微软官方商店包的技术方法，应用本身的服务可用性以 Meta 官方政策为准；请遵守所在地法律法规与服务条款。

本教程最后核验于 2026-12-29（产品 ID 与安装方法长期通用），后续仅在官方分发方式或依赖发生破坏性变更时按需维护。欢迎在 [Issues](https://github.com/YOIMIYA66/muse-windows-install/issues/new/choose) 使用「地区实测反馈 / Region Test Feedback」模板提交不同地区或 Windows 版本下的实测情况。
