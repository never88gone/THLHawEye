# THLHawEye

Apple tvOS 标准对数视力表应用与 `THLEyeChartFramework`（支持 CocoaPods 与 Swift Package Manager）。

## 功能特点

- 基于国家标准对数视力表（GB/T 11533-2011）视角公式，按电视尺寸与人眼观看距离物理校准 E 字视标大小。
- 提供 **50mm 屏幕实体参照刻度**，可使用标准银行卡比对屏幕尺寸换算精度。
- 支持 **标准整表自测** 与 **分眼引导互动测验**（交替遮眼引导 + 遥控器方向判读 + 综合评估报告与本机历史档案）。
- 支持通过 `THLTVTopShelf` 自定义 Apple TV 桌面应用图标与主屏幕顶部 Top Shelf 展示封面。

## 安装依赖与运行

```bash
xcodegen generate
pod install
open THLHawEye.xcworkspace
```

在 Xcode 中选择 `THLHawEye` Scheme 与目标 Apple TV 设备/模拟器运行即可。
