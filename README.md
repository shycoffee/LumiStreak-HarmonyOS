# ✦ 鸿光习惯 · LumiStreak (HarmonyOS NEXT)

> **基于 Apple App Store 全球付费榜精选调研，面向 HarmonyOS NEXT 原生重构的极简习惯养成与专注计时应用。**
> 独创 **「东方光韵 · Luminous Orbital」** 鸿蒙界面设计语言，100% ArkTS + ArkUI 原生构建，零第三方依赖、零广告、纯本地隐私优先。

![HarmonyOS NEXT](https://img.shields.io/badge/HarmonyOS%20NEXT-API%2020--24-0A59F7?style=flat-square)
![ArkTS](https://img.shields.io/badge/ArkTS-100%25%20Native-0D9488?style=flat-square)
![Build](https://img.shields.io/badge/hvigorw-Zero%20Warnings-2DD4BF?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-F59E0B?style=flat-square)

---

## 📊 为什么选择「习惯养成 + 专注计时」？

在调研 Apple App Store 全球（美、中、英、德、日）付费应用排行榜后，我们发现 **Streaks**（Apple Design Award 获奖应用）与 **Forest** 长期占据效率付费榜前列。它们具备三大特征：
1. **高频刚需且反订阅疲劳**：用户愿意为无广告、纯本地、高审美的自我管理工具买单；
2. **规模精炼，适合快速完整落地**：无需重型后端，可在短周期内交付打磨至极致的原生体验；
3. **与鸿蒙 NEXT 生态高度契合**：光影材质、弹性动效、万能卡片与一多适配能带来超越原版 iOS 的耳目一新体验。

完整榜单调研与竞品评估矩阵见 👉 [docs/MARKET_ANALYSIS.md](docs/MARKET_ANALYSIS.md)

---

## 🎨 独特界面语言：「东方光韵 · Luminous Orbital」

我们没有照搬 iOS 扁平高饱和风格，而是专门为鸿蒙 NEXT 设计了一套全新视觉语言：
- **双境光影主题**：支持 **「宣纸晨光」**（温润暖白 `#F6F5F0`）、**「星夜琉璃」**（深邃靛黑 `#0B0F1A`）及 **跟随鸿蒙系统深浅色自适应**。
- **六大东方矿物光色**：鸿蒙蔚蓝、翡翠青瓷、琥珀晨光、珊瑚朱砂、紫藤暮烟、黛青星夜。
- **全自研 ArkUI Canvas 动效与可视化**：
  - 🌀 **日轨光晕仪表盘 (`SolarHaloDashboard`)**：动态双轨渐进光环 + 发光星点；
  - 💫 **光环习惯卡片 (`HabitHaloCard`)**：`curves.springMotion` 弹性微交互 + 矿物光环进度；
  - ⏱️ **光环专注计时器 (`FocusTimerSheet`)**：为冥想、阅读等计时习惯内置沉浸式倒计时光环；
  - 🟩 **90 日光年热力矩阵 (`HeatmapCanvas`)** & **7 日节律光波图 (`RhythmWaveChart`)**；
  - 🪟 **鸿蒙万能卡片预览 (`ServiceCardPreview`)**：实时联动当前打卡进度的 2×4 服务卡片展示。

详细设计规范见 👉 [docs/DESIGN_LANGUAGE.md](docs/DESIGN_LANGUAGE.md)

---

## ✨ 核心功能

- **多模式习惯追踪**：支持 **轻触打卡**（如早睡、运动）、**多次计数**（如每日 6 杯水）、**光环专注计时**（如阅读 20 分钟、正念 10 分钟）。
- **时段筛选与一多适配**：支持「全部光环 / 晨光 / 日间 / 星夜 / 已点亮」快捷筛选；采用 `GridRow` 自动适配手机（2 列）与折叠屏/平板（3–4 列）。
- **精选模板一键创建**：内置 8 款高频习惯模板，同时支持自定义标题、激励副标题、16 款徽章图标、6 种矿物光色与目标步进器。
- **确定性连击与洞察引擎 (`StreakEngine`)**：精准计算当前连击（含次日宽限机制）、历史最佳连击、累计点亮、近 7 日达成率与 30 日圆满天数。
- **100% 本地隐私存储**：基于 `@kit.ArkData` `Preferences` 持久化，开箱内置 21 天示例节律数据，首次启动即可体验完整光环与热力图效果。

---

## 🏗️ 项目结构

```text
LumiStreak/
├── AppScope/                          # 应用全局配置与自定义鸿蒙分层图标 (layered_image)
├── entry/src/main/ets/
│   ├── entryability/EntryAbility.ets  # 应用入口、系统深浅色监听与本地仓库初始化
│   ├── theme/DesignTokens.ets         # 「东方光韵」双主题与东方矿物色系 Token
│   ├── model/
│   │   ├── HabitModels.ets            # 强类型 ArkTS 领域模型
│   │   └── HabitTemplates.ets         # 精选模板与首次启动种子数据
│   ├── utils/
│   │   ├── DateUtils.ets              # 日期键、周历与计时器纯函数工具
│   │   └── StreakEngine.ets           # 连击统计、91 日热力矩阵与 7 日节律算法引擎
│   ├── data/HabitRepository.ets       # @kit.ArkData Preferences 持久化仓库
│   ├── components/
│   │   ├── SolarHaloDashboard.ets     # 日轨光晕仪表盘 (Canvas)
│   │   ├── HabitHaloCard.ets          # 光环习惯卡片 (Canvas + SpringMotion)
│   │   ├── HeatmapCanvas.ets          # 90 日光年热力图 (Canvas)
│   │   ├── RhythmWaveChart.ets        # 7 日节律光波图 (Canvas Bezier)
│   │   ├── FocusTimerSheet.ets        # 光环专注计时半模态弹层
│   │   ├── HabitEditorSheet.ets       # 习惯新建/编辑半模态弹层
│   │   └── ServiceCardPreview.ets     # 鸿蒙 2x4 万能服务卡片实时预览
│   └── pages/
│       ├── Index.ets                  # 悬浮琉璃胶囊底栏与全局状态编排
│       ├── TodayView.ets              # 今日光环主页
│       ├── InsightsView.ets           # 节律洞察页
│       └── StudioView.ets             # 灵感空间（主题/卡片/隐私数据）
├── docs/
│   ├── MARKET_ANALYSIS.md             # App Store 全球付费榜调研报告
│   └── DESIGN_LANGUAGE.md             # 「东方光韵」界面设计语言规范
└── tools/
    ├── generate_icons.py              # 零依赖生成鸿蒙 NEXT 分层应用图标
    └── test_engine.mjs                # 结构完整性与连击/日期引擎自动化测试
```

---

## 🚀 快速构建与运行

### 环境要求
- **DevEco Studio** (HarmonyOS NEXT 6.0 / API 20+)
- **HarmonyOS SDK** `6.0.0(20)` ~ `6.1.1(24)`

### 方式一：DevEco Studio 打开
1. 克隆仓库并在 DevEco Studio 中打开 `LumiStreak` 目录。
2. 等待自动同步完成，使用内置 **Previewer** 或真机/模拟器运行 `entry` 模块即可体验。

### 方式二：命令行构建与测试
```bash
# 1. 运行结构与核心连击算法单元测试
node tools/test_engine.mjs

# 2. 使用 hvigorw 编译打包 HarmonyOS NEXT HAP
hvigorw assembleHap --no-daemon
```

---

## 📄 开源协议

本项目基于 [MIT License](LICENSE) 开源，欢迎鸿蒙开发者交流、二次创作与贡献！
