# GitHub Actions 构建与授权说明

本工程的可安装 IPA 必须在 macOS runner（`macos-15`）上链接；Linux 主机只做离线结构校验，不生成 Mach-O。

## 1. 仓库与认证现状

- 仓库：`yiyangzhang2645/MinecraftLauncher-AppleDevice`（私有），默认分支 `main`。
- 源码经 GitHub OAuth 会话推送；本机 `gh` 未登录、无 `GITHUB_TOKEN`，不索要密码、验证码、个人访问令牌（PAT）或证书私钥。
- 凭据不写入本工程、IPA 或日志。

## 2. Actions 启用确认

在仓库 **Settings → Actions → General** 中确认 Actions 已启用（允许 workflow 运行）；若 Actions 被禁用，`push` 与 `workflow_dispatch` 均不会启动 runner。

## 3. 推送与触发

- 触发方式：推送 `main` 分支自动触发；也可在仓库网页 **Actions → Build Minecraft Launcher unsigned IPA → Run workflow** 手动触发。
- 工程不使用本机 `git push`；文件经 API 提交到 `main`。

## 4. Runner 流程

1. `validate`（`ubuntu-latest`）：执行 `scripts/ci_local_check.sh`（语法、残留扫描、凭据文件扫描、基岩 scheme 常量、商店跳转常量扫描）。
2. `build-ipa`（`macos-15`）：检查 `make / curl / zip / python3 / xcrun / sips` 与 iPhoneOS SDK；`make all` 编译链接 arm64 可执行文件并打包；`make verify` 离线校验 IPA。
3. 上传 artifact：`MinecraftLauncher-IPA-unsigned-unverified`。

## 4.1 Codemagic 备选构建路线

仓库根目录提供 `codemagic.yaml`，在 macOS M2 机器上复用现有 Makefile：`bash scripts/ci_local_check.sh` → `make all` → `make verify`，artifact 为 `artifacts/*.ipa`。配置不执行签名，不引用证书、描述文件、私钥或凭据。

- **免费个人档（官方定价页记录）**：每月 500 分钟 macOS M2 构建额度，每月 1 日重置；免费档仅 1 个并发；Team 账户不享受免费分钟。超额后 M2 按分钟计费；绑卡是开启超额计费或购买年付套餐时的步骤，免费注册页面要求以 Codemagic 实际显示为准。
- **仓库授权**：Codemagic 注册与 GitHub 仓库连接必须由用户本人在 Codemagic 网页完成；本工程不索要 GitHub 密码、验证码、PAT、私钥或签名凭据。
- **触发**：在 Codemagic 网页连接 `MinecraftLauncher-AppleDevice` 后，选择 `main` 分支并扫描 / 识别 `codemagic.yaml`，再手动启动 `Minecraft Launcher unsigned IPA (macOS M2)` 工作流。
- **Onboarding 问卷**：注册第二个下拉字段是必选问卷项，但只是问卷选择；`codemagic.yaml` 不读取、也不依赖该选择。选 **GitHub Actions** 或 **Other CI/CD tool** 均可；进入主后台后再连接仓库即可。下拉框卡住时可刷新页面继续。后续面向用户的操作说明以图形后台流程为主，不展开命令行细节。
- **产物**：与 GitHub Actions 路线相同，下载构建产物后解压取出 `Payload/` 内单独未签名 `.ipa`；外层打包文件不作为安装包。

## 5. 交付提取规则

- CI artifact 以 ZIP 形式上传；**交付前解压 ZIP，取出 `Payload/` 内的单独 `.ipa`**，最终不交付外层 ZIP。
- IPA 为 unsigned / unverified 候选包；由 SideInstaller 在设备侧重签名后侧载。
- 不得在未真机复测前宣称安装成功。

## 6. 可能的阻塞与排查位置

| 现象 | 排查位置 |
| --- | --- |
| Runner 报缺少 SDK / `xcrun` 找不到 iphoneos | 工具检查步骤输出；确认 `macos-15` 镜像 Xcode 命令行工具完整 |
| clang 编译错误 | `make all` 的 `.m` 文件报错行；本工程无第三方依赖，仅链接系统 UIKit / Foundation / CoreGraphics / QuartzCore |
| `make verify` 报可执行位或 Mach-O 错误 | 检查链接产物权限与架构（应为 arm64 `MH_MAGIC_64`） |
| verify 报 framework / dylib / 游戏二进制 | 检查 `Payload/MinecraftLauncher.app/Frameworks` 与新增链接库；本外壳边界要求内嵌为 0 |
| Actions 无法手动触发 | 仓库 Actions 未启用；分支缺少 `.github/workflows/build-ipa.yml`；仓库权限不足 |

## 6.1 当前阻塞记录（2026-12-16）

- 当前没有可用的 macOS / Xcode 命令行工具编译环境；用户无 Mac，云 Mac 成本高，Edge / Henge 中的 macOS 环境均闪退。
- Linux 主机缺少 iPhoneOS SDK、`clang`/`ld64` 与 Mach-O 链接能力；不在 Linux 主机、浏览器或 Henge 中尝试构建 iOS 可执行文件，也不安装 Linux macOS 虚拟机作为交付路线。
- 可行路径仅有：① GitHub Actions 额度恢复后触发 `macos-15` runner 完成编译链接；② Codemagic 免费 M2 额度内运行 `codemagic.yaml`；③ 用户取得一台装有 Xcode CLT 的可用 Mac 后本地执行 `make all` 与 `make verify`。
- 缺少 arm64 Mach-O 的本地草稿归档不是安装包，不得作为可安装 IPA 交付；`verify_ipa.py` 的 `executable_ok` 为 false 时即属于此类草稿。

## 7. 边界提醒

- 工程不内嵌 Java / 基岩游戏本体、JRE、`.jar`、模组或第三方动态库。
- 基岩版条目仅在本地 `canOpenURL("minecraft://")` 判定已安装时显示；未安装时隐藏条目 / 卡片，不显示商店跳转按钮。
- 外壳不保存账号密码、验证码、令牌、证书私钥或描述文件。
