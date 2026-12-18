# 糖葫芦视力表 / THLHawEye

Apple tvOS 全屏标准对数视力表应用与 `THLEyeChartFramework`（支持 CocoaPods 与 Swift Package Manager）。

- 中文名称：**糖葫芦视力表**
- 英文名称：**THLHawEye - TV Eye Chart**

## 视觉设计与应用截图

### 桌面图标与 Top Shelf

| 桌面应用图标 | Top Shelf 全宽横幅 |
| :---: | :---: |
| <img src="assets/readme/icon_preview.png" alt="桌面应用图标" width="320" /> | <img src="assets/readme/topshelf_wide.png" alt="Top Shelf 全宽横幅" width="520" /> |

### 核心界面预览

| 全屏标准对数视力表 | 屏幕尺寸与视距物理校准 |
| :---: | :---: |
| <img src="fastlane/screenshots/zh-Hans/01_fullscreen_chart.png" alt="全屏标准对数视力表" width="420" /> | <img src="fastlane/screenshots/zh-Hans/05_calibration.png" alt="屏幕尺寸与视距物理校准" width="420" /> |

| 分眼引导遮眼提示 | 遥控器互动测验 |
| :---: | :---: |
| <img src="fastlane/screenshots/zh-Hans/02_guided_occlusion.png" alt="分眼引导遮眼提示" width="420" /> | <img src="fastlane/screenshots/zh-Hans/03_interactive_test.png" alt="遥控器互动测验" width="420" /> |

| 视力评估综合报告 | 桌面图标与 Top Shelf 设置 |
| :---: | :---: |
| <img src="fastlane/screenshots/zh-Hans/04_vision_report.png" alt="视力评估综合报告" width="420" /> | <img src="assets/readme/settings_desktop.png" alt="桌面图标与 Top Shelf 设置" width="420" /> |

## 功能特点

- 基于国家标准对数视力表（GB/T 11533-2011）视角公式，按电视尺寸（32"~120"）与人眼观看距离（1.5m~5.0m）物理校准 E 字视标大小。
- **100% 全屏双栏视力表灯箱**：同屏完整呈现 `4.0 ~ 5.3`（小数 `0.1 ~ 2.0` / `20/200 ~ 20/10`）14 排 5×5 几何比例视标。
- 内置 **50mm 屏幕实体参照刻度**，可用标准银行卡短边（54mm）贴屏比对尺寸精度。
- 支持 **分眼引导互动测验**、双眼平衡分析报告与本机历史档案记录。
- 内置 **简体中文（zh-Hans）与英文（en）** 双语 `.strings` 资源包，方便扩展多语言。
- 支持通过 `THLTVTopShelf` 自定义 Apple TV 桌面应用图标与 Top Shelf 展示封面。

## 本地运行

```bash
xcodegen generate
pod install
open THLHawEye.xcworkspace
```

在 Xcode 中选择 `THLHawEye` Scheme 与目标 Apple TV 设备或模拟器运行即可。

## Fastlane 与 App Store 审核准备

- `fastlane/metadata/`：已分别配置纯中文（`zh-Hans`：`糖葫芦视力表`）与纯英文（`en-US`：`THLHawEye - TV Eye Chart`）App Store 名称、副标题、简介、关键词、更新说明、隐私网址与审核备注。
- `fastlane/screenshots/`：已包含中英文各 5 张 `3840x2160` 4K Apple TV 无透明通道截图，也可运行下方命令重新自动采集与同步：

```bash
fastlane tvos generate_screenshots
fastlane tvos upload_metadata
fastlane tvos upload_screenshots
fastlane tvos prepare_release
```
