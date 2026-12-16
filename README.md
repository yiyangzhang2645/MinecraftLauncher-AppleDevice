# Minecraft Launcher — iPad 启动器外壳（独立自研工程）

## 1. 项目定位与能力边界

本工程是一个 **iOS / iPadOS 启动器外壳（shell）**，与旧的阳光 Java（Sunshine Java）桌面/Java 工程完全独立，不继承旧界面、旧视图控制器或旧资源。

**外壳不做、也不内嵌：**

- 不内嵌 Minecraft Java 版或基岩版游戏本体、运行时、引擎、资源包或破解客户端；
- 不内置 Java 运行时（JRE / libjvm），不打包任何游戏 `.jar`；
- 不复制微软 / Mojang 官方启动器二进制、图标、宣传图、新闻文案、图片或视频封面；
- 不保存任何 Apple ID、微软 / Minecraft 账号密码、短信 / 邮箱验证码、访问令牌、证书私钥或描述文件；
- 不伪造“游戏已启动”“JIT 已生效”“已强制横屏”等状态。

**外壳提供的能力（第一版）：**

- 首页导航卡片：Java 版卡片（本地导入配置文件登记，仅展示，不启动游戏）；基岩版 Bedrock 条目仅在本地检测到已安装时出现；
- 账号入口：仅打开微软官方账号网页；登录必须走官方 OAuth 网页流程，外壳不接收、不存储凭据；
- 官方新闻板块：运行时从官方公开 RSS / 网页 / API 拉取标题、摘要、官方链接与远程缩略图；无公开接口时显示占位卡片与外链，不伪造列表；
- 设置页：语言切换入口、能力边界说明、关于与官方链接；
- 启动遮罩：黑底、中央抽象角色占位区（无角色图片素材）、右下角状态文案（“正在登录…”“正在检查更新…”）与自研 `CAShapeLayer` 旋转圈；更新检查仅在官方公开版本信息可用时进行，无结果不伪造“最新版”状态；有新版本弹窗询问，确认跳转官方下载页，取消进入当前版本，无更新进入首页。

### 首页布局（独立自研，仅参考原版节奏）

- 左侧导航栏：Home、Java Edition、Windows / 基岩版（仅本地已安装时显示）、Dungeons、Legends、新闻、设置；
- 右侧主区顶部标签：开始游戏、配置、Realms、皮肤、更新说明（非“开始游戏”标签本期为占位）；
- 中央横幅占位区；底部左侧版本选择行、中央绿色开始游戏按钮、右侧账号名占位；
- 紧凑深色布局、稳定按钮尺寸与对齐；不使用大圆角漂浮卡片、渐变堆砌或无意义装饰；
- Dungeons、Legends 在 iPad 无官方入口，只做占位与外链，不提供可运行游戏。

### 基岩版检测口径

- 第三方 iOS App 无法读取 Apple ID 购买记录；已安装状态仅通过 `canOpenURL("minecraft://")` 判断；
- **已安装：** 侧边栏显示基岩版条目与“打开游戏”，并尝试 `minecraft://` 唤起；
- **未安装：** 侧边栏条目不显示（卡片一并隐藏）；不显示 App Store 跳转按钮或任何其他跳转按钮，也不做任何重定向；
- 隐藏只能基于本地安装状态；不存在按购买记录隐藏或显示基岩版的逻辑。

### 产品条目可见性

- 未来接入官方微软 / Minecraft 授权登录后，侧边栏产品条目仅展示官方授权接口返回的产品；接口未返回的产品不得呈现为已购买或可用；
- 本阶段未接入产品接口，产品类条目默认不进入侧边栏；Home、新闻、设置为导航占位；
- 外壳不读取 Apple ID 的 App Store 购买记录，也不实现购买历史检测。

## 2. 目录结构

```text
MinecraftLauncher-iPad/
├── App/                          # Objective-C / UIKit 外壳源码
│   ├── main.m（由 Makefile 编译；入口见 AppDelegate）
│   ├── AppDelegate.h/.m
│   ├── RootViewController.h/.m
│   ├── HomeViewController.h/.m    # 游戏卡片 + 新闻板块 + 设置入口
│   ├── BedrockLauncher.h/.m      # 基岩版：本地安装检测 + scheme 唤起（无 App Store 跳转）
│   ├── AccountService.h/.m       # 官方账号网页入口（不收集凭据）
│   ├── NewsFeedService.h/.m
│   ├── NewsItem.h/.m
│   ├── ProductCatalogService.h/.m
│   ├── SettingsViewController.h/.m
│   └── GlassBackgroundView.h/.m   # 代码绘制渐变背景，无图片素材
├── Resources/
│   ├── Base.lproj/LaunchScreen.storyboard
│   ├── zh-Hans.lproj/ en.lproj/Localizable.strings
│   └── icon/                     # 代码生成的占位图标（抽象几何图形）
├── scripts/
│   ├── verify_ipa.py             # 离线 IPA 结构 / 可执行位 / plist / 残留检查
│   ├── ci_local_check.sh
│   ├── gen_icon.py
│   └── package_appicons.sh
├── Info.plist                    # 外壳 Bundle 声明
├── entitlements.plist            # 签名占位 entitlements（不含证书 / 描述文件）
├── Makefile                      # macOS runner 构建；Linux 无 iOS SDK 不链接
├── .github/workflows/build-ipa.yml
└── docs/
    ├── BOUNDARIES.md
    ├── CI-SETUP.md
    └── SIDEINSTALLER-NOTES.md
```

## 3. 构建路线

- **原生链接所需环境：** macOS + Xcode 命令行工具（`xcrun`、iphoneos SDK、arm64 clang）。Mach-O 可执行文件只能在 macOS 上链接。
- **本 Linux 云主机：** 无 iOS SDK / Swift / Xcode / `ld64`，`make native` 在此环境按设计失败，不生成伪造 Mach-O；离线校验脚本只检查归档结构，不签名、不安装、不启动。
- **不在 Linux 上跑 macOS 虚拟机：** Linux 主机无法链接 iOS Mach-O，也不把 macOS VM 作为交付路线；真实构建优先使用 GitHub Actions 的 macOS runner（workflow 中 `build-ipa` 任务 `runs-on: macos-15`），其次是装有 Xcode CLT 的实体 Mac。
- **签名边界：** workflow 与 Makefile 不执行 `codesign`、不附带描述文件或证书；候选 IPA 保持未签名，由 SideInstaller 在设备侧重签名。
- CI：`validate`（ubuntu-latest）跑本地检查；`build-ipa`（macos-15）执行 `make all` 与 `make verify`，上传 IPA artifact。推送、仓库授权与触发步骤见 `docs/CI-SETUP.md`。

### Runner 构建前审计项

- **可执行权限：** 链接产物由链接器生成默认可执行文件；`verify_ipa.py` 检查 `CFBundleExecutable` 条目的 `S_IXUSR` 可执行位与 arm64 Mach-O magic。
- **依赖：** 仅链接系统框架 UIKit、Foundation、CoreGraphics、QuartzCore；无第三方 Pod、SPM 包、内嵌 framework 或 dylib，CI 无需安装依赖。
- **资源打包：** `LaunchScreen.storyboard`、中英文 `Localizable.strings`、占位图标 PNG 与 `Contents.json`、entitlements 占位文件由 Makefile `assets` 目标复制进 `Payload/MinecraftLauncher.app`。
- **构建方式：** 本工程不使用 `.xcodeproj` / Swift 包；Makefile 调用 `xcrun --sdk iphoneos clang` 编译链接 Objective-C / UIKit 外壳。

## 4. SideInstaller 侧载与兼容性检查清单

交付前由 `scripts/verify_ipa.py` 与 `scripts/ci_local_check.sh` 检查：

1. **Payload 布局：** 归档内仅 `Payload/<AppName>.app`；无 `__MACOSX`、绝对路径或 `..` 条目；
2. **可执行权限：** `CFBundleExecutable` 指向的文件为常规文件且带可执行位；Mach-O 为 arm64 64 位；
3. **Info.plist：** Bundle ID、`APPL` 包类型、iPad 家族（UIDeviceFamily 含 2）、`minecraft` 查询方案、自有 URL scheme 齐全；
4. **Frameworks / dylib：** 外壳不内嵌任何第三方 framework 或 dylib；系统框架仅在编译期链接，不进入 Bundle；
5. **entitlements 占位：** 工程内 `entitlements.plist` 仅含 `get-task-allow` 占位；签名由 SideInstaller 等侧载工具在设备侧完成；IPA 本身为未签名候选包；
6. **无凭据文件：** 无 `.p12`、`.mobileprovision`、私钥、token 或账号密码记录。

SideInstaller 可开启 JIT；本外壳不假设 LiveContainer / 全能签未开 JIT 的闪退场景，兼容性目标以 SideInstaller 侧载为准。

## 5. 账号与 OAuth 边界

- 首页“账号”按钮打开微软官方账号网页（`https://account.microsoft.com/`）；
- 外壳不实现登录表单，不输入密码、不接收验证码、不保存访问令牌；
- 未来若接入官方 OAuth，必须使用系统浏览器 / `SFSafariViewController` 的官方网页授权流程；令牌不得写入 Bundle、沙盒或日志。

## 6. 基岩版条目行为

- **已安装：** `canOpenURL("minecraft://")` 为真时，侧边栏显示基岩版条目与“打开游戏”，通过 `minecraft://` 深链唤起基岩版；
- **未安装：** 侧边栏条目 / 卡片整体隐藏；不显示 App Store 跳转按钮或任何其他跳转按钮，不打开任何外链，不做重定向；
- 隐藏判断只基于本地安装状态；外壳不读取 Apple ID 购买记录；
- `minecraft` 方案已在 `LSApplicationQueriesSchemes` 声明；
- 外壳不下载、不安装、不运行基岩版游戏。

## 7. 新闻板块边界

- 仅接入官方公开 RSS / 网页 / API；条目在运行时加载，本地 Bundle 不缓存官方新闻文案、图片或视频封面；
- 缩略图为远程 URL，运行时按需加载；不把官方图片打包进 IPA；
- 当前阶段未配置公开 feed 端点，UI 显示占位卡片；点击外链打开官方新闻网页；不伪造新闻列表。

## 8. 合规与禁止项

- 不索取 Apple ID、微软 / Minecraft 账号密码、验证码、证书私钥或 token；
- 不内置盗版 Minecraft 客户端、绕过正版认证的下载地址或第三方破解资源；
- 不使用旧工程名称、旧界面截图或旧资源；
- 不把启动器外壳改名为其他产品；Bundle ID 默认 `com.mclauncher.ipad`。

## 9. 交付物说明

- GitHub Actions artifact 以 ZIP 形式上传（平台限制）；**交付前解压 ZIP，取出 `Payload/` 内的 `.ipa`，最终只交付单独的 `.ipa` 文件，不交付外层 ZIP。**
- 候选 IPA 为 **unsigned / unverified**：需由用户使用 SideInstaller（或其他自有签名工具）在设备侧签名侧载；不得宣称已安装成功或真机通过。
- 真机第一批验证目标：iPad 首页不闪退、Java / 基岩卡片行为正确、新闻占位卡片与外链可用、设置页可打开。

## 10. 来源记录

- App Store 页面（id479516143，Mojang AB，仅作来源记录；外壳源码不引用该链接，未安装基岩版时不跳转）：https://apps.apple.com/hk/app/minecraft/id479516143
- Bedrock 深链前缀 `minecraft://`（Microsoft Learn, Deep Link Handlers）：https://learn.microsoft.com/en-gb/minecraft/creator/reference/content/deep-links?view=minecraft-bedrock-stable
