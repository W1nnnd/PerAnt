# Contributing to PerAnt

[English](#english) · [简体中文](#简体中文)

## English

Use [GitHub Issues](https://github.com/W1nnnd/PerAnt/issues) for bugs and proposals. For a bug, include the app version, Android version and CPU architecture, steps to reproduce, and the expected and actual results. Remove API keys and personal content from logs and screenshots.

### Run the checks

Install Flutter 3.50.0 (Dart 3.14.0) from the [Flutter SDK archive](https://docs.flutter.dev/install/archive), Python 3 and a Bash environment. From the repository root, run:

```sh
tool/flutterw pub get --enforce-lockfile
tool/check
```

`tool/check` runs Python tests, Dart formatting, workspace analysis, and the Core, Gateway, platform and app tests. The Python checks cover both README files. For the Android SDK setup, APK build and install commands, see [Build from source](README.md#build-from-source).

### Prepare a pull request

- Describe the change and include the checks you ran. For changes to device behaviour, exercise the affected flow in the regular APK and report the device or emulator, API level and architecture.
- For UI changes, include a screenshot of the affected screen. Check the flow at a narrow width and enlarged system text, and record any layout limitation you saw.
- Keep the [English README](README.md) and [Simplified Chinese README](README.zh-CN.md) in sync when changing features, install links or supported devices. Add version-specific verification to [Development status](docs/DEVELOPMENT_STATUS.md).
- Version the [Gateway](packages/perant_gateway/README.md) separately from the app. For a Gateway interface change, cover the affected protocol in its tests and document the change in the package.
- Use `SPDX-License-Identifier: MIT` in new PerAnt source files. Keep existing third-party notices. Remove personal content and generated build artifacts before publishing a patch.

## 简体中文

通过 [GitHub Issues](https://github.com/W1nnnd/PerAnt/issues) 报告问题或提出建议。报告缺陷时，请写明应用版本、Android 版本和 CPU 架构、复现步骤、预期和实际结果。分享日志或截图前请去掉 API Key 和私人内容。

### 运行检查

从 [Flutter SDK 归档](https://docs.flutter.dev/install/archive)安装 Flutter 3.50.0（Dart 3.14.0），并准备 Python 3 和 Bash 环境。在仓库根目录运行以下命令。

```sh
tool/flutterw pub get --enforce-lockfile
tool/check
```

`tool/check` 执行 Python 测试、Dart 格式检查、全仓静态分析，以及核心、Gateway、平台和应用测试。Python 检查包含两份 README。Android SDK、打包和安装命令见[从源码构建](README.zh-CN.md#从源码构建-android-apk)。

### 提交改动

- 说明改动内容和已执行的检查。涉及设备行为时，用普通 APK 跑通受影响的流程，记录设备或模拟器、API 级别及架构。
- 界面改动附上对应页面截图。在窄屏和放大系统字体下走一遍流程，记录发现的布局限制。
- 功能、安装链接或设备支持发生变化时，同步[英文 README](README.md)与[简体中文 README](README.zh-CN.md)。版本验收结果写入[开发状态](docs/DEVELOPMENT_STATUS.md)。
- [Gateway](packages/perant_gateway/README.md) 独立于应用编号。修改 Gateway 接口时，更新包内说明和受影响协议的测试。
- 新建 PerAnt 自研源码文件使用 `SPDX-License-Identifier: MIT`，保留原有第三方声明。发布补丁前清除私人内容和生成的构建产物。
