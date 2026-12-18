fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## tvos

### tvos generate_screenshots

```sh
[bundle exec] fastlane tvos generate_screenshots
```

自动运行 UI 测试并采集 App Store 中英文 4K 无透明通道截图 (3840x2160)

### tvos build_ipa

```sh
[bundle exec] fastlane tvos build_ipa
```

配置 tvOS App Store 签名并打包 IPA

### tvos upload_metadata

```sh
[bundle exec] fastlane tvos upload_metadata
```

仅同步 App Store 元数据（描述、关键词、分级、隐私网址、审核备注）

### tvos upload_screenshots

```sh
[bundle exec] fastlane tvos upload_screenshots
```

上传中英文 App Store 4K tvOS 屏幕快照

### tvos beta

```sh
[bundle exec] fastlane tvos beta
```

构建并上传至 TestFlight

### tvos prepare_release

```sh
[bundle exec] fastlane tvos prepare_release
```

构建并准备 App Store 提审（上传 IPA、元数据与截图，不自动提交审核）

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
