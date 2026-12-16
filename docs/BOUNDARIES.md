# 功能与版权边界

## 自研要求

- 外壳代码、界面布局、图标与背景均为本工程独立实现；可参考公开启动器的使用流程与布局思路，但不得复制官方启动器二进制、图标、宣传素材或界面截图。
- 布局节奏可参考原版启动器：左侧账号区与导航栏，右侧标签页、横幅占位、版本行与开始按钮；整体深色、紧凑、整卡触控。视图层级、约束、配色与文案均独立实现，不照搬官方截图、图标、插画、字体或宣传文案。
- 背景由 `GlassBackgroundView` 以 `CAGradientLayer` 代码绘制；图标由 `scripts/gen_icon.py` 用 Python 标准库（zlib + struct）生成纯色抽象占位图，不含任何 Minecraft 方块纹理、角色形象或官方 logo。

## 游戏本体边界

| 项目 | 本外壳 |
| --- | --- |
| Java 版游戏引擎 / 资源 | 不内嵌 |
| 基岩版游戏本体 | 不内嵌 |
| Java 运行时（JRE / libjvm） | 不内嵌 |
| 游戏 `.jar`、模组、整合包资源 | 不打包进 IPA |
| 第三方 framework / dylib | 不内嵌 |

## 账号凭据边界

- 不采集、不缓存、不持久化：Apple ID、微软 / Minecraft 账号密码、二次验证码、OAuth 令牌、刷新令牌、证书私钥、描述文件。
- 登录入口仅跳转官方网页；如需后续接入 OAuth，授权回调与令牌处理必须在官方网页流程内完成，外壳不得留存凭据。

## 新闻内容边界

- 仅官方公开来源（官方 RSS、官方网页、官方公开 API）。
- 标题、摘要、链接、缩略图 URL 在运行时获取；Bundle 内不保存官方新闻文案、图片、视频封面。
- 无可用公开接口时展示占位卡片 + 官方外链；禁止编造新闻条目、日期或缩略图。

## 基岩版可见性边界

- 第三方 App 无法读取 Apple ID App Store 购买记录；外壳只通过 `canOpenURL("minecraft://")` 判断本地是否安装基岩版。
- 已安装：侧边栏显示基岩版条目与“打开游戏”，通过 `minecraft://` 唤起。
- 未安装：侧边栏条目 / 卡片整体隐藏；不显示 App Store 按钮或任何其他跳转按钮，不跳转商店、不打开外链、不做重定向。
- 隐藏 / 显示只反映本地安装状态；不存在基于购买记录的判定。

## 产品授权记录与条目可见性

- 2026-12-16 Xbox / 微软商店成功页显示已购买 **Minecraft Java & Bedrock Edition**；该记录只作为账号侧购买事实留存，外壳不会据此在侧边栏伪造已购或可用入口。
- 后续接入微软官方 OAuth 与产品授权接口后，侧边栏产品条目仅展示官方接口返回的产品；接口未返回的产品不得标记为已购买或可用。
- 外壳仍不能读取 Apple ID 的 App Store 购买记录；基岩版本地安装状态只通过 `canOpenURL("minecraft://")` 判断，与微软 / Xbox 侧购买记录无关。

## 外部链接（已核实）

- App Store Minecraft（id479516143，Mojang AB，仅作来源记录；外壳源码不引用该链接，未安装基岩版时不跳转）：https://apps.apple.com/hk/app/minecraft/id479516143
- Bedrock 深链 `minecraft://`：https://learn.microsoft.com/en-gb/minecraft/creator/reference/content/deep-links?view=minecraft-bedrock-stable
- 官方新闻网页（外链占位）：https://www.minecraft.net/en-us/news

## 导航占位条目边界

- **Dungeons / Legends**：iPad 无官方独立入口；外壳侧边栏仅保留占位条目与官方外链说明，不打包对应游戏资源，不伪造可运行入口。
- **Realms / 皮肤 / 配置 / 更新说明标签**：本期为占位视图；不连接官方服务器，不读取账号个人资料。

## 收藏 / 快捷入口面板边界（后续可选）

- 未来若做“游戏库 / 收藏面板”，只展示用户手动添加的快捷入口；面板不扫描、不枚举已安装 App，也不读取其他 App 的私有数据、文档或沙盒内容。
- 除 `minecraft://` 本地安装检测外，不通过 scheme 探测其他 App；其他游戏条目不做已安装状态判断。
- Minecraft 基岩版入口仍只按 `canOpenURL("minecraft://")` 的本地安装状态显示，与收藏面板相互独立。
