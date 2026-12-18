# THLHawEye

Apple tvOS 全屏标准对数视力表应用与 `THLEyeChartFramework`（支持 CocoaPods 与 Swift Package Manager）。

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

在 Xcode 中选择 `THLHawEye` Scheme 与目标 Apple TV 设备/模拟器运行即可。

## Fastlane 与 App Store 审核准备

- `fastlane/metadata/`：已预置简体中文（`zh-Hans`）与英文（`en-US`）App Store 名称、副标题、简介、关键词、更新说明、隐私网址与审核备注。
- `fastlane/screenshots/`：已包含中英文各 5 张 `3840x2160` 4K Apple TV 无透明通道截图，也可运行下方命令重新自动采集：

```bash
fastlane tvos generate_screenshots
fastlane tvos upload_metadata
fastlane tvos upload_screenshots
fastlane tvos prepare_release
```
