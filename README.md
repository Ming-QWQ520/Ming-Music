# MingMusic

<div align="center">

**高颜值 · 高可玩性的液态玻璃风格音乐播放器**

Android 端：Flutter 3.47.5 · Material Design 3 · Riverpod · just_audio + audio_service
Windows 端：**YesPlayMusic 3.1.1 源码构建，品牌定制为 MingMusic**（QuickJS 插件引擎 + 网易云源插件）

</div>

---

## 项目简介

MingMusic 是一款跨端音乐播放器：

- **Android 端**：基于 Flutter 与网易云音乐 API 的原生客户端，提供登录、搜索、
  发现推荐、歌单、云盘、本地音乐、逐字歌词与可深度自定义的沉浸式播放页，
  实现真后台播放（通知栏 / 锁屏媒体控制）。
- **Windows 端**：**完整使用 [YesPlayMusic](https://github.com/qier222/YesPlayMusic)
  项目源码**构建（源码随本仓库 `desktop/yesplaymusic/` 目录分发），并已替换发行标识：
  产物 `ming_music.exe`、显示名/图标为 MingMusic、数据目录 `%APPDATA%\MingMusic`；
  通过其内置的 QuickJS 插件系统加载**网易云源插件**，扫码登录后即为网易云插件样式：
  云盘、歌单、排行榜、每日推荐、逐字歌词与音质切换一应俱全。

> [!Warning]
> 提示：本项目目前处于早期测试版，功能正在持续迭代中，如有 Bug 请及时提 Issues。

## 使用 YesPlayMusic 源码的说明（Windows 端）

### 为什么使用 YesPlayMusic

YesPlayMusic 3.x 是一个以「应用本体不带任何在线音乐服务，音乐源全部由插件提供」
为设计理念的 Flutter 桌面播放器：应用内置 QuickJS 引擎，每个插件是一个包含
`plugin.json` 与 JavaScript 模块的文件夹，运行在独立 Isolate 中，具备完整的
权限声明、数据隔离与登录流程托管能力。这一架构与网易云生态天然契合：

1. **插件化音源**：网易云源插件实现 `search / stream / account / lyrics` 等标准
   接口，音质档位（标准 / 高音质 / 无损 / Hi-Res）、扫码登录、云盘浏览全部按
   插件协议实现，播放权限严格遵循账号会员、地区与版权限制；
2. **无服务端依赖**：插件运行在应用内部，不需要 Node.js 或外部 API 服务器；
3. **代码复用声明**：Windows 端 UI 与功能即 YesPlayMusic 上游
   （`desktop/yesplaymusic/` 与上游 `qier222/YesPlayMusic` main 分支同源），
   本仓库仅做**发行版定制**，不修改其核心播放与插件逻辑。

### 发行版定制内容（MingMusic 发行补丁）

| 定制 | 位置 | 说明 |
| --- | --- | --- |
| 内置网易云源插件 | `desktop/yesplaymusic/assets/bundled-plugins/netease/` | 随应用分发的网易云源插件（扫码登录、云盘、歌单、榜单、歌词） |
| 插件自动播种 | `lib/state.dart → seedBundledPlugins()` | 首次启动把 `assets/bundled-plugins/` 内的插件复制到用户插件目录（`%APPDATA%\MingMusic\plugins\`），已存在同 id 目录不覆盖 |
| **MingMusic 品牌定制** | `desktop/yesplaymusic` 全域 | Dart 包名 `ming_music_desktop`、产物 `ming_music.exe`、方法通道前缀 `ming_music/*`、MCP 工具名 `ming_*`、数据目录 `%APPDATA%\MingMusic`、窗口/托盘/安装包显示名与图标 MingMusic；上游版权声明与许可证按 GPL-3.0 完整保留 |
| 遥测与更新源中性化 | `lib/analytics.dart`、`lib/updater.dart` | 上游 GA4 匿名统计上报已停用（测量 id 置空）；「检查更新」指向本仓库 Releases |
| 插件图标 | `assets/plugins/netease.png` | 设置 → 插件页显示未安装图标 |
| Windows 打包流水线 | `.github/workflows/windows_build.yml` | analyze + test + 品牌校验 + `flutter build windows --release`，产物 zip 内附 `netease-plugin/` 源文件夹（可手动重装/更新） |

### Windows 端使用流程

1. 从 **Actions → Windows Build** 手动触发构建，下载
   `ming-music-windows-x64` 产物并解压；
2. 运行 `ming_music.exe`，首次启动已自动安装「网易云音乐」插件；
3. 侧边栏底部头像切换音乐来源为 **NetEase Cloud Music**，点击 **Sign in** 用
   网易云音乐 App 扫码并在手机上确认登录；
4. 在 设置 → 插件 → 网易易云音乐 → 设置 中选择音质（默认跟随播放器）。

> 插件目录（Windows）：`%APPDATA%\MingMusic\plugins\<id>\`
> 插件数据（Windows）：`%APPDATA%\MingMusic\plugin-data\<id>\`
> 卸载/更新插件均可由 设置 → 插件 完成；产物包内附 `netease-plugin/`
> 源文件夹，可通过「Install from Local Folder…」手动重装。

### 版权与致谢

- `desktop/yesplaymusic/` 目录内容来自
  [YesPlayMusic](https://github.com/qier222/YesPlayMusic)（**GPL-3.0 License**），
  版权声明见该目录 `LICENSE` 与 `THIRD_PARTY_NOTICES.md`；本仓库仅替换发行标识
  （包名 / 产物名 / 通道前缀 / 数据目录 / 显示名 / 图标），未删改其版权与许可声明。
  GPLv3 代码可依其条款并入 AGPLv3 项目，本仓库根目录以 AGPL-3.0 发布；
  `desktop/yesplaymusic/` 目录内的代码继续遵循其原 GPL-3.0 许可；
- 内置网易云源插件来自社区插件
  `github.com/lymzzyh/ypm-plugin-netease`（随包附其 `LICENSE` 与
  `README.zh-CN.md`），仅作分发封装，遵循其原有许可；
- 感谢 YesPlayMusic 与 NeteaseCloudMusicApiEnhanced 社区的开源工作。

## Android 端核心亮点

- 🎵 **真后台播放**：`audio_service` 前台服务 + 通知栏/锁屏媒体控制
  （播放、暂停、上一首、下一首），切歌与队列持久化完整闭环
- 🪟 **液态玻璃**：`LiquidGlassContainer` 封装（BackdropFilter + ImageFilter.blur），
  仅用于 Mini 播放条与底部导航栏两处，提供低端机自动降级开关
- 🎨 **高度自定义播放页**：显示模式 / 封面样式 / 背景模糊与变暗 / 歌词排版与
  逐字着色 / 底部功能条按钮自定义与排序，全部设置实时生效并序列化到本地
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
| 框架 | Flutter 3.47.5 stable（Dart 3） | YesPlayMusic 3.1.1 源码（Flutter 3.50.1，Dart ^3.14），品牌定制 MingMusic |
| 状态管理 | flutter_riverpod 2.6.x | Riverpod + AppState |
| 音频引擎 | just_audio ^0.10 + audio_service ^0.18 | media_kit（libmpv） |
| 插件系统 | — | QuickJS 引擎（独立 Isolate） |
| 音源 | 网易云 API 直连 | 网易云源插件（扫码登录） |

## 目录结构

```
Ming-Music/
├── .github/workflows/
│   ├── android_build.yml              # Android CI：analyze + test + 构建 APK（手动触发）
│   └── windows_build.yml              # Windows CI：YesPlayMusic analyze + test + 构建 exe（手动触发）
├── android/                           # Android 工程
├── windows/                           # MingMusic Flutter Windows 工程保留（未随发行版构建）
├── lib/                               # Android 端 Flutter 源码（feature-first）
│   ├── core/                          #   API / 路由 / 存储液态玻璃容器等基础组件
│   ├── features/
│   │   ├── auth/                      #   登录（扫码 / Cookie）
│   │   ├── discover/                  #   发现 / 搜索 / 歌单详情
│   │   ├── library/                   #   我的音乐 / 云盘 / 本地 / 听歌排行
│   │   ├── player/                    #   播放页 / 歌词 / 缓存 / 播放内核
│   │   ├── settings/                  #   设置
│   │   └── shell/                     #   主骨架（底部导航：发现 / 搜索 / 我的）
│   └── ...
├── desktop/yesplaymusic/              # Windows 端 = YesPlayMusic 源码（见上文说明）
│   ├── lib/                           #   应用源码（插件系统 / 播放 / UI）
│   ├── assets/bundled-plugins/netease #   内置网易云源插件（首启自动播种）
│   └── ...                            #   windows/ native/ docs/ test/ 等
├── test/                              # Android 端单元测试
└── README.md
```

## 构建与开发

### Android 端

```bash
flutter pub get
flutter analyze   # 必须零问题
flutter test      # 全量单测
flutter build apk --release
```

### Windows 端（YesPlayMusic）

```bash
cd desktop/yesplaymusic
flutter pub get          # 需要 Flutter 3.50.1+（Dart ^3.14）
flutter analyze
flutter test
flutter build windows --release
# 产物：build/windows/x64/runner/Release/ming_music.exe
```

内置插件更新：替换 `desktop/yesplaymusic/assets/bundled-plugins/netease/`
内容即可，首启播种逻辑只在用户插件目录缺少该 id 时复制。

## 许可证

- MingMusic Android 端源码：见仓库根 `LICENSE`（AGPL-3.0）；
- `desktop/yesplaymusic/`：来自 YesPlayMusic，遵循其原 **GPL-3.0** 许可
  （见该目录 `LICENSE` 与 `THIRD_PARTY_NOTICES.md`）；
- 内置网易云源插件：随包附其原仓库 `LICENSE`（MIT）。
