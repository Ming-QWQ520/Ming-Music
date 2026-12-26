# MingMusic

<div align="center">

**高颜值 · 高可玩性的跨端音乐播放器**

Android 端：Flutter 3.50.1 · Material Design 3 · Riverpod · just_audio + audio_service
Windows 端：**YesPlayMusic 3.1.1 源码构建，品牌定制为 MingMusic**（原生内置网易云源直连 musicapi.mingqwq.top，同时保留 YesPlayMusic 原版插件生态）

</div>


**MingMusic** — a cross-platform music player built from one Flutter codebase: Android (Flutter 3.50 · Riverpod · just_audio) and Windows (a customised YesPlayMusic build). NetEase Cloud Music first-class, with word-by-word lyrics and an immersive player page.

---

## 项目简介

MingMusic 是一款跨端音乐播放器，**单一代码库（一个 Flutter 工程）同时产出 Android 与 Windows 两个端**：

- **Android 端**（`lib/features` 等）：基于 Flutter 与网易云音乐 API 的原生客户端，
  提供登录、搜索、发现推荐、歌单、云盘、本地音乐、逐字歌词与可深度自定义的
  沉浸式播放页，实现真后台播放（通知栏 / 锁屏媒体控制）。
- **Windows 端**（`lib/windows`）：**完整使用 [YesPlayMusic](https://github.com/qier222/YesPlayMusic)
  项目源码**构建，并按 MingMusic 发行版定制：产物 `ming_music.exe`、显示名 / 图标
  MingMusic、数据目录 `%APPDATA%\MingMusic`、自绘紧凑标题栏与本项目圆角 App 图标。
  网易云音源为**原生内置且默认选中**（`lib/windows/netease`，直接对接 Android 端所用的
  同一 API 部署 `musicapi.mingqwq.top`）：扫码登录、云盘、歌单、排行榜、每日推荐、
  逐字歌词、音质切换一应俱全；同时**恢复了 YesPlayMusic 原版插件机制**（QuickJS
  引擎 + 插件安装器 + 17 语言文案），可直接安装上游插件生态中的音源插件。

> [!Warning]
> 提示：本项目目前处于早期测试版，功能正在持续迭代中，如有 Bug 请及时提 Issues。

## 使用 YesPlayMusic 源码的说明（Windows 端）

### 为什么使用 YesPlayMusic

YesPlayMusic 3.x 是一个以「应用本体不带任何在线音乐服务」为设计理念的 Flutter
桌面播放器：自绘无边框窗口、黑胶播放页、心动模式 / 私人漫游电台、SWR 磁盘缓存、
跨账号缓存命名空间、乐观更新等桌面播放器完整体验。其 UI 与产品形态与本项目
Windows 端的诉求完全一致：

1. **完整桌面体验**：`lib/windows` 保留了 YesPlayMusic 的全部 UI 与播放能力
   （窗口几何记忆 / 托盘 / 全局快捷键 / 均衡器 / ReplayGain / 频谱）；
2. **无服务端依赖**：音乐数据由应用内原生 HTTP 客户端直接请求 API 部署，不需要
   Node.js 或外部进程；
3. **代码复用声明**：Windows 端 UI 与功能即 YesPlayMusic 上游
   （`qier222/YesPlayMusic` main 分支同源），本仓库按 GPL-3.0 完整保留其版权与
   许可声明（见 `docs/yesplaymusic/LICENSE` 与 `THIRD_PARTY_NOTICES.md`）。

### 发行版定制内容（MingMusic 补丁）

| 定制 | 位置 | 说明 |
| --- | --- | --- |
| 源码并入主工程 | `lib/windows/` | YesPlayMusic 源码树直接存放于主工程 `lib/windows`（不再是独立工程），共享一份 pubspec / 依赖 / 测试与 CI |
| 原生网易云音源（默认选中） | `lib/windows/netease/`、`lib/windows/state.dart` | 原内置「网易云源插件」的 Dart 原生实现（`netease_client.dart` 传输层 + `netease_mapping.dart` 协议映射 + `netease_source.dart` 全 op 面），对接 `musicapi.mingqwq.top`（NeteaseCloudMusicAPI Enhanced，与 Android 端同一部署、同一套端点）；**默认音乐源为网易云**（首启即选中，排序第一），安全回退仍为本地音乐（离线始终可用） |
| 插件机制恢复（QuickJS） | `lib/windows/plugin/`、`native/quickjs/` | **恢复 YesPlayMusic 原版插件系统**：QuickJS 引擎（quickjs-ng 合并源 + qjs_shim 封装，不定义 QJS_BUILD_LIBC —— 插件无文件/进程能力）、插件安装器（zip / GitHub 链接）、插件设置 / 诊断 / UI 宿主页、17 语言全部 plugin 文案；适配 YesPlayMusic 插件生态，随包不内置任何插件 |
| MCP / 遥测移除 | `lib/windows/` | MCP Server 与 GA4 遥测保持删除；`hook/build.dart` 保留播放器所需原生库 + 新增 `ming_qjs` 插件引擎库 |
| **MingMusic 品牌定制** | `lib/windows`、`windows/` 全域 | 产物 `ming_music.exe`、方法通道前缀 `ming_music/*`、数据目录 `%APPDATA%\MingMusic`、窗口 / 托盘 / 安装包显示名与图标 MingMusic；上游版权声明与许可证按 GPL-3.0 完整保留 |
| 自绘标题栏紧凑化 | `lib/windows/shell.dart` | 拖拽条 72px → 44px → **36px**，窗口按钮 40×28 → **34×24**，各页标题带整体上移 8px（紧凑顶栏） |
| 侧栏品牌图标 | `lib/windows/shell.dart` | YesPlayMusic 椭圆 logo → 本项目圆角 App 图标（`assets/icon/app_icon.png`，与 Android 端同图） |
| 听歌打卡对齐 | `lib/windows/music/scrobble.dart`、`lib/windows/netease/netease_source.dart` | **与 Android 端完全相同的双端点上报**：① `/scrobble` 开播 2.5s 打卡（最近播放 + 听歌排行）；② `/scrobble/v1` 切歌 / 播完上报实际收听时长（听歌足迹，isAutoNext 语义一致）；Last.fm 式插件生态广播（last.fm / ListenBrainz 等）由插件机制承担，互不重复 |
| 歌单能力对齐 Android 端 | `lib/windows/netease/netease_source.dart`、`lib/windows/pages/` | 修改歌单名称 / 描述 / 封面（「编辑歌单资料」弹窗，与 Android 端分步保存一致）；收藏 / 取消收藏歌单；音乐库歌单页「全部 / 我创建的 / 收藏的」三分类，创建者头像正确渲染 |
| 品牌图标方形圆角 | `assets/icon/`、`windows/runner/resources/` | App 图标与窗口 / 托盘 ico 均为方形圆角（ico 含 16→256 七档全尺寸，不出现直角方形） |
| 更新源中性化 | `lib/windows/updater.dart` | 「检查更新」指向本仓库 Releases |
| Windows 打包流水线 | `.github/workflows/windows_build.yml` | 单工程 analyze（0 error / 0 warning 闸门）+ 全量 test + 源码布局校验 + `flutter build windows --release` + 产物校验 |

### Windows 端使用流程

1. 从 **Actions → Windows Build** 手动触发构建，下载
   `ming-music-windows-x64` 产物并解压；
2. 运行 `ming_music.exe` —— **音乐源默认已是网易云**（无需手动切换；
   侧边栏头像菜单可随时切换 本地音乐 / 网易云 / 已安装插件）；
3. 点击 **登录**，用网易云音乐 App 扫码并在手机上确认登录；
4. 在 设置 → 音乐源 → 网易云音乐 → 设置 中选择音质（默认跟随播放器），
   也可开启「隐藏歌词翻译」；
5. 如需其他音源：设置 → 插件 → 从 zip / GitHub 链接安装 YesPlayMusic
   生态插件（随包不内置任何插件，网易云为原生源）。

> 音源数据存储（Windows）：`%APPDATA%\MingMusic\netease-storage.json`
> （登录 cookie / 红心缓存种子 / 音源设置），缓存位于 `%APPDATA%\MingMusic\cache\`。

### 版权与致谢

- `lib/windows/` 目录内容来自
  [YesPlayMusic](https://github.com/qier222/YesPlayMusic)（**GPL-3.0 License**），
  版权声明见 `docs/yesplaymusic/LICENSE` 与 `THIRD_PARTY_NOTICES.md`；本仓库仅替换
  发行标识（产物名 / 通道前缀 / 数据目录 / 显示名 / 图标），移除 MCP / 遥测，
  并保留其原版插件机制，未删改其版权与许可声明。GPLv3 代码可依其条款并入
  AGPLv3 项目，本仓库根目录以 AGPL-3.0 发布；`lib/windows/` 内的代码继续遵循其
  原 GPL-3.0 许可。
- 感谢 YesPlayMusic 与 NeteaseCloudMusicApiEnhanced 社区的开源工作。

## Android 端核心亮点

- 🎵 **真后台播放**：`audio_service` 前台服务 + 通知栏/锁屏媒体控制
  （播放、暂停、上一首、下一首），切歌与队列持久化完整闭环
- 🪟 **液态玻璃**：`LiquidGlassContainer` 封装（BackdropFilter + ImageFilter.blur），
  仅用于 Mini 播放条与底部导航栏两处，提供低端机自动降级开关
- 🎨 **高度自定义播放页**：显示模式 / 封面样式 / 背景模糊与变暗 / 歌词排版与
  逐字着色（已唱 / 未唱双色可还原默认）/ 底部功能条按钮自定义与排序，全部设置
  实时生效并序列化到本地；封面⇄歌词切换为几何过渡（缩放 + 上浮 + 分段淡入）
- 💿 **唱片架**：我的页新增「唱片架」（收藏专辑），书架模式（书脊陈列 +
  年份时间轴滑杆）与 3D Coverflow 流动模式（透视轮播 + 倒影 + 背景主色）
  双视图，与 Windows 端同源同风格
- 🎤 **逐字歌词**：yrc 逐词擦除动画 + LRC 回退，支持翻译 / 音译副行、
  双击行 seek、拖动浏览与「时刻保持居中」跟随
- 🧭 **发现页**：YesPlayMusic 风格问候语头部（日期 + 时段问候 + 昵称）、
  个性化推荐卡带真实歌单封面、每日推荐、私人雷达、私人漫游（自动补歌）、
  榜单精选可自定义勾选
- 🔍 **全类目搜索**：综合 / 单曲 / 歌单 / 专辑 / 歌手 / MV / 用户 / 歌词
  八类筛选，综合页按官方 order 分区块展示；搜索页位于底部导航栏
  （发现 / 搜索 / 我的）
- ☁️ **云盘与本地**：登录后自动同步音乐云盘（列表 / 播放 / 删除 / 上传本地音乐）；
  本地音乐 MediaStore 扫描，授权后在我的页显示歌曲总数
- ⚡ **性能自律**：高频区域全部 `RepaintBoundary` 隔离 + Riverpod `select` 精细订阅，
  进度走独立 `positionProvider` StreamProvider

## 技术栈

| 维度 | Android 端 | Windows 端 |
| --- | --- | --- |
| 框架 | Flutter 3.50.1 stable（Dart ^3.14） | 同一工程（`lib/windows`，YesPlayMusic 3.1.1 源码，品牌定制 MingMusic） |
| 状态管理 | flutter_riverpod 2.6.x | AppState + ChangeNotifier |
| 音频引擎 | just_audio ^0.10 + audio_service ^0.18 | media_kit（libmpv） |
| 音源 | 网易云 API 直连（`lib/core/api`） | 原生网易云源（`lib/windows/netease`，直连同一 API 部署） |
| 入口分发 | `lib/main.dart` 按平台：Android → 移动端 UI；Windows → YesPlayMusic UI | |

## 目录结构

```
Ming-Music/
├── .github/workflows/
│   ├── android_build.yml              # Android CI：analyze + test + 构建 APK（手动触发）
│   └── windows_build.yml              # Windows CI：analyze + test + 布局校验 + 构建 exe（手动触发）
├── android/                           # Android 工程
├── windows/                           # Windows runner（自绘标题栏 / 托盘 / 单实例 / 媒体会话）
├── native/                            # 原生 C：mpv 回调保护 / WASAPI 采集 / 频谱 /
│                                      # 窗口几何 / QuickJS（native/quickjs + qjs_shim.c）
├── hook/                              # 原生资产构建钩子（hook/build.dart，含 ming_qjs）
├── lib/
│   ├── main.dart                      # 统一入口：Windows → YesPlayMusic UI；其余 → 移动端 UI
│   ├── app.dart, core/, features/     # Android 端源码（feature-first）
│   │   ├── auth/                      #   登录（扫码 / Cookie）
│   │   ├── discover/                  #   发现 / 搜索 / 歌单详情
│   │   ├── library/                   #   我的音乐 / 云盘 / 本地 / 听歌排行
│   │   ├── player/                    #   播放页 / 歌词 / 缓存 / 播放内核
│   │   ├── settings/                  #   设置
│   │   └── shell/                     #   主骨架（底部导航：发现 / 搜索 / 我的）
│   └── windows/                       # Windows 端 = YesPlayMusic 源码树（GPL-3.0）
│       ├── netease/                   #   原生网易云音源（musicapi.mingqwq.top 直连，默认选中）
│       ├── plugin/                    #   YesPlayMusic 原版插件引擎（QuickJS）
│       ├── music/, pages/, ui/        #   播放器 / 页面 / 组件（上游同源）
│       ├── l10n/                      #   17 语言 arb + 生成文件
│       └── ...
├── test/                              # 全部单元测试（Android + Windows 端）
├── integration_test/                   # Windows 端 e2e
├── docs/yesplaymusic/                 # 上游版权文档（LICENSE / THIRD_PARTY_NOTICES 等）
└── README.md
```

## 构建与开发

两端共用一套命令，按目标平台构建：

```bash
flutter pub get        # 需要 Flutter 3.50.1+（Dart ^3.14）
flutter analyze        # 0 error / 0 warning（info 级遵循既有口径）
flutter test           # 双端全量单测（含 Windows 端 1091 项）

# Android 端
flutter build apk --release

# Windows 端（在 Windows 机器上）
flutter build windows --release
# 产物：build/windows/x64/runner/Release/ming_music.exe
```

Windows 端开发说明：音源配置（API 域名）位于
`lib/windows/netease/netease_client.dart` 的 `defaultBaseUrl`；音源设置
（音质 / 歌词翻译）持久化于 `%APPDATA%\MingMusic\netease-storage.json`，
可随时在 设置 → 音乐源 中调整。

## 许可证

- MingMusic Android 端源码：见仓库根 `LICENSE`（AGPL-3.0）；
- `lib/windows/`：来自 YesPlayMusic，遵循其原 **GPL-3.0** 许可
  （见 `docs/yesplaymusic/LICENSE` 与 `THIRD_PARTY_NOTICES.md`）。
