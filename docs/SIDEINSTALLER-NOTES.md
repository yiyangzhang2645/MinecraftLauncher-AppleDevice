# SideInstaller 兼容性检查清单

目标安装器：SideInstaller（可开启 JIT）。本清单对应 `scripts/verify_ipa.py` 的离线检查项；真机表现需在 SideInstaller 签名侧载后复测。

## 1. Payload 布局

- 归档根下为 `Payload/MinecraftLauncher.app/`；
- 无 `__MACOSX/`、无绝对路径、无 `..` 路径穿越条目；
- `.app` 目录内包含 `Info.plist`、可执行文件、启动屏、本地化字符串与图标资源。

## 2. 可执行文件

- `CFBundleExecutable` 指定的文件存在且为常规文件；
- 文件带可执行权限位（`chmod 755` 由 Makefile 在打包阶段保证）；
- Mach-O 为 arm64 64 位；校验脚本读取文件头 magic（`MH_MAGIC_64`）。

## 3. Info.plist 关键字段

- `CFBundlePackageType = APPL`；
- `CFBundleIdentifier = com.mclauncher.ipad`（可被 `BUNDLE_ID` 覆盖）；
- `UIDeviceFamily` 同时包含 iPhone（1）与 iPad（2）；
- `LSApplicationQueriesSchemes` 声明 `minecraft`（基岩版安装检测所需）；
- 自有 URL scheme `mclauncher` 声明在 `CFBundleURLTypes`；
- `MinimumOSVersion = 15.0`（Xcode 27 / iPhoneOS 27 SDK 最低支持 iOS 15.0）；
- iPad 方向集合含竖屏与左右横屏。

## 4. Frameworks / dylib

- 外壳 Bundle 内不出现 `Frameworks/*.framework`，也不出现任何 `.dylib`；
- UIKit、Foundation、CoreGraphics、QuartzCore 为编译期系统框架链接，不嵌入 Bundle；
- 减少内嵌动态库可降低侧载包在不同签名环境下的加载失败面。

## 5. Entitlements 与签名占位

- `entitlements.plist` 仅含 `get-task-allow` 占位；
- 不附带描述文件、证书、私钥；IPA 交付时为未签名候选包；
- SideInstaller 在设备侧完成重签名与 entitlements 注入；JIT 能力由安装器侧提供，外壳不假设其他安装器的 JIT 状态。

## 5.1 基岩版安装检测与可见性

- 仅 `canOpenURL("minecraft://")` 判断本地安装状态；不读取 Apple ID 购买记录；
- **已安装：** 侧边栏显示基岩版条目与“打开游戏”，并尝试 scheme 唤起；
- **未安装：** 侧边栏条目 / 卡片整体隐藏；不显示 App Store 按钮或任何其他跳转按钮，不做重定向；
- 隐藏只能基于本地安装状态；不存在按购买记录隐藏或显示基岩版的逻辑；
- 离线检查（`ci_local_check.sh`）确认源码与 Info.plist 不含 `apps.apple.com`、`itms-apps` 等商店跳转常量。

## 5.2 产品条目可见性

- 官方授权接口返回的产品才进入侧边栏；接口未返回的产品不得标记为已购买或可用；
- 本阶段产品列表为空，Home / 新闻 / 设置为占位导航。

## 6. 体积与残留

- 不打包旧工程目录、旧截图、旧运行时缓存；
- 校验脚本扫描条目路径，拒绝 `sunshine`、`amethyst`、`伊阳`、`java_runtimes`、`splitview` 等旧残留；
- 第一版优先小体积、可安装，不追求大包体积。

## 7. 构建环境与阻塞记录

- Mach-O 可执行文件只能在 macOS 上链接；Linux 主机无 iOS SDK / `ld64`，不安装 macOS 虚拟机作为交付路线。
- CI：`validate` 运行于 `ubuntu-latest`；`build-ipa` 运行于 `macos-15`（macOS runner，非 `macos-latest` 标签，为固定版本镜像）。
- 外壳为 Objective-C / UIKit，无 Swift 文件，也无 `swift build` / `xcodebuild` 步骤；构建由 Makefile 调用 `xcrun --sdk iphoneos clang` 完成。
- workflow 与 Makefile 不执行 `codesign`、不附带描述文件或证书；候选 IPA 保持未签名，由 SideInstaller 在设备侧重签名。
- 当前阻塞（2026-12-16）：无可用 macOS / Xcode CLT 环境；Linux 主机不能链接 Mach-O，Edge / Henge 的 macOS 环境闪退，不在这些环境中尝试构建。等待 GitHub Actions 额度恢复后由 `macos-15` runner 编译，或取得可用 Mac 本地编译。无 Mach-O 的草稿归档不得标注为可安装 IPA。
- Linux 云主机缺少 `xcodebuild` / `swiftc` / `clang` / `ld64` / iPhoneOS SDK；可安装 IPA 必须在 macOS runner 或装有 Xcode CLT 的 Mac 上链接产出。

## 8. 复测记录位（真机填写）

| 项目 | 结果 | 备注 |
| --- | --- | --- |
| SideInstaller 导入 IPA | 待复测 | |
| 启动遮罩：状态文案与旋转圈 | 待复测 | |
| 首页启动不闪退 | 待复测 | |
| 基岩条目：未安装时侧边栏隐藏、无任何跳转按钮 | 待复测 | |
| 基岩条目：已安装 scheme 唤起 | 待复测 | |
| 新闻占位卡片与外链 | 待复测 | |
| 设置页打开与语言切换 | 待复测 | |
