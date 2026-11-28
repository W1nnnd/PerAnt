<!-- 修改 README.md（English）或 README.zh-CN.md（简体中文）时，请同步另一份。 -->

<p align="center">
  <img src="apps/perant/assets/branding/perant-launcher-icon-1024.png" alt="PerAnt 小蚁 App 图标" width="96">
</p>

<h1 align="center">PerAnt · 小蚁</h1>

<p align="center">
  <a href="README.md">English</a> · <b>简体中文</b>
</p>

<p align="center">
  以对话为入口的手机个人智能体工作台。<br>
  你和模型在同一台本地“电脑”里查资料、跑 Linux 工具、改文件，再把结果带回对话。
</p>

<p align="center">
  <a href="https://github.com/W1nnnd/PerAnt/releases"><img alt="最新发布" src="https://img.shields.io/github/v/release/W1nnnd/PerAnt?include_prereleases&label=release"></a>
  <img alt="Android 10+ arm64" src="https://img.shields.io/badge/Android-10%2B%20arm64-3DDC84?logo=android&logoColor=white">
  <img alt="Flutter 3.50" src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white">
  <a href="LICENSE"><img alt="GPL-3.0-only" src="https://img.shields.io/badge/license-GPL--3.0--only-blue"></a>
</p>

<p align="center">
  <a href="https://w1nnnd.github.io/PerAnt/">项目首页</a> ·
  <a href="#下载与安装">下载</a> ·
  <a href="#快速上手">快速上手</a> ·
  <a href="docs/DEVELOPMENT_STATUS.md">开发状态</a> ·
  <a href="CONTRIBUTING.md">参与贡献</a>
</p>

> [!NOTE]
> PerAnt 处于早期开发预览。当前源码为 **0.0.35+2044**，实现和验证集中在 **Android ARM64**。公开安装包最新为 0.0.14 真机验收包，带完整对应源码的是 0.0.1。下文介绍的部分功能在 0.0.15 及以后加入，需要[从源码构建](#从源码构建-android-apk)。iOS 运行时、长期后台和实体手机验收仍在开发计划中。

<details>
<summary><b>目录</b></summary>

- [简介](#简介)
- [快速上手](#快速上手)
- [界面预览](#界面预览)
- [功能](#功能)
- [授权与数据边界](#授权与数据边界)
- [下载与安装](#下载与安装)
- [验证情况与已知限制](#验证情况与已知限制)
- [路线图](#路线图)
- [从源码构建 Android APK](#从源码构建-android-apk)
- [架构](#架构)
- [文档](#文档)
- [常见问题](#常见问题)
- [参与贡献](#参与贡献)
- [致谢](#致谢)
- [许可](#许可)

</details>

## 简介

PerAnt 把手机变成一台你和模型共用的电脑。对话是主入口，普通聊天不会动用电脑。写好任务后点输入框旁的电脑按钮（「用电脑做这件事」）并确认授权，模型才能在应用内的 Linux 工作区查看网页、运行命令、操作桌面和读写文件。你可以随时接管，改完再交回给小蚁继续。

Flutter 负责共享界面与业务逻辑，原生组件连接 Linux、图形桌面和浏览器。复杂任务使用你自行配置的 OpenAI 格式兼容 API。资料检索、会议纪要等基础工作也能交给设备上的本地模型离线完成。界面参考 nanoMuse 的对话优先思路，可视化 Linux 参考 [Tiny Container](https://github.com/Cateners/tiny_container)。

## 快速上手

1. 在搭载 Android 10 或更新版本的 ARM64 手机上安装[公开预览包](#下载与安装)，也可以[构建当前源码](#从源码构建-android-apk)。
2. 首次启动时选择模型服务并填写 API Key。也可以先跳过，之后从对话菜单打开「模型与偏好设置」。
3. 发送一句「请回复 OK」，确认小蚁能回应。要发起电脑任务，写下要做的事，点输入框旁的「用电脑做这件事」，查看授权范围并确认。

「电脑」页可打开工作区，在支持的设备上从 APK 离线安装 Linux。「文件」页可新建或导入文档。

## 界面预览

截图来自 Android 模拟器上运行的普通 APK，均为原图，未经重绘。列表中是验收时创建和导入的示例资料。版本与来源见[截图说明](docs/images/README.md)。

<table>
  <tr>
    <th>对话首页 · 0.0.27</th>
    <th>电脑工作区 · 0.0.27</th>
    <th>文档资料 · 0.0.28</th>
  </tr>
  <tr>
    <td><a href="docs/images/home-android-v027.png"><img src="docs/images/home-android-v027.png" alt="小蚁问候、开场建议与输入框" width="220"></a></td>
    <td><a href="docs/images/computer-android-v027.png"><img src="docs/images/computer-android-v027.png" alt="浏览器和工作文件位于 Linux 设备说明上方" width="220"></a></td>
    <td><a href="docs/images/files-android-v028.png"><img src="docs/images/files-android-v028.png" alt="本机文档、新建和导入入口与示例资料列表" width="220"></a></td>
  </tr>
  <tr>
    <th>任务记录 · 0.0.29</th>
    <th>工作文件 · 0.0.30</th>
    <th>模型设置 · 0.0.31</th>
  </tr>
  <tr>
    <td><a href="docs/images/tasks-android-v029.png"><img src="docs/images/tasks-android-v029.png" alt="任务记录列表与阅读网页摘录入口" width="220"></a></td>
    <td><a href="docs/images/work-files-android-v030.png"><img src="docs/images/work-files-android-v030.png" alt="工作文件按网页标题列出保存的摘录" width="220"></a></td>
    <td><a href="docs/images/model-settings-android-v031.png"><img src="docs/images/model-settings-android-v031.png" alt="当前模型及验证按钮位于配置编辑区上方" width="220"></a></td>
  </tr>
</table>

## 功能

### 对话与模型

- 支持多会话、任务进度、逐步操作记录和用户接管。任务卡列出保存份数和发送文字的次数，任务记录按保存的网页标题显示。
- 首次引导可以跳过。内置 OpenAI、Claude、Gemini、DeepSeek、通义千问 / 百炼、Kimi、GLM / 智谱、MiniMax 共 8 家预设。也可以自定义 OpenAI 格式服务的地址、协议（Chat Completions / Responses）、模型和采样参数。
- 可从当前服务读取模型列表或手填 ID，并保存、切换多个配置。连接测试发送固定短文本，工具测试用两轮固定消息核对工具调用。「模型与偏好设置」页顶显示正在使用的模型、协议和验证结果，编辑中的配置选「保存并启用」后才切换。
- 在「引用本机资料提问」中预览并勾选最多五段原文或记忆，只把所选材料发给已配置的模型。

### 手机里的 Linux 电脑

- 内置 PRoot、Alpine 3.24.4（aarch64）和 Python 3.14.10，首次使用时从 APK 离线安装。提供真实的 PTY 终端和共享的 `/workspace`，返回实际输出、退出码、取消和超时结果。
- Xfce 图形桌面包含 Thunar、Mousepad、终端以及 LibreOffice Writer / Calc / Impress，应用按需启动。深色窗口、窄屏任务栏和大尺寸按钮适配触屏。
- 你和模型共用同一个桌面会话。模型按截图坐标操作键鼠。你接管修改后交回，模型从新画面继续。离开查看页即停止取帧并释放图像，Linux 应用继续保留。
- 设备无法运行 Linux 时（例如 x86_64 模拟器），电脑页会说明原因，浏览器和工作文件仍可使用。

### 原生浏览器与网页摘录

- 基于 Android 原生 WebView。地址栏独占一行，底部可前进、后退、保存网页文字和查看上一次的保存回执。断网或证书验证失败时会显示原因，点「重试」重新打开原网址。[Android 浏览器原图](docs/images/browser-android-v032.png)
- 「保存网页文字」和模型工具 `browser_save_page` 把正文、来源、保存时间和截断说明写成新的 Markdown（总预算 256 KiB）。保存不覆盖已有文件，也不会停止已就绪的桌面。
- 在「电脑 → 工作文件」按网页标题打开摘录，打开时比对当前内容与保存时是否一致。在运行中的 Linux 桌面保存后，点「返回桌面并定位」由 Thunar 选中文件，再用 Mousepad 编辑。
- 在「任务记录」点「阅读网页摘录」可离线阅读，需要时切换到编辑。保存中断后，可从小蚁的任务或「工作文件」核对写入结果。

### 文件、资料与记忆

- 「文件 → 文档资料」可以新建或导入 TXT、Markdown、DOCX 和文字 PDF。编辑时可直接切换预览并从底部保存。确认版本后，底栏可导出 PDF。历史版本、差异和离线 Word 导出在「文档操作」菜单中。[Android 编辑器原图](docs/images/document-editor-android-v034.png)
- 中文关键词检索基于 SQLite FTS4，点命中片段会打开对应修订并选中原文。可选的离线语义检索使用约 24.1 MB 的 BGE 中文模型，在「文件 → 资料备份与诊断 → 离线语义检索」下载或导入。
- 「资料备份与诊断 → 长期记忆」可查看、修改和删除本机提取的偏好，也可暂停自动提取。
- 工作区备份包含文档及历史、对话、任务、偏好和记忆，不包含凭据。
- 「电脑工作区」提供共享文件浏览、UTF-8 编辑、SHA256 冲突检测和 Markdown 预览。

### 本地模型与内容产出

- 在「模型与偏好设置 → 本地中文模型」下载或导入 Qwen3.5 0.8B / 2B（GGUF Q4_K_M），下载可续传。大小和 SHA-256 校验通过后，选择 2K 或 4K 上下文，再由 llama.cpp 在 CPU 上离线运行。底部可发起离线回答或停止生成，查资料和创建笔记前会请你确认。[Android 本地模型页原图](docs/images/local-model-android-v035.png)
- 会议纪要支持 1–5 份资料，合计最多 2 万字，先分段归纳再汇总。正文只引用原文句子，每条引文附资料修订和字位。已完成的分段和汇总会保存，中断后重新打开原资料并加载同一模型即可继续。
- 编辑器可以润色选中的 1–320 字，并显示逐字差异。
- 已确认的资料可以生成可编辑的课件大纲，导出可在 PowerPoint 中继续编辑的 PPTX。也可以生成静态 HTML，在 Android 工作区修改源码并离线预览。
- 安装 Linux 或本地模型前会显示空间预算，Android 同时显示应用所在分区的可用容量。

## 授权与数据边界

- 普通聊天不获得文件、截图或键鼠权限。电脑任务逐次授权。发送前可核对目标服务、模型、完整请求地址和数据范围，还可滚动查看消息全文。点「改一改再发」回到原草稿继续编辑。[Android 授权弹层原图](docs/images/authorization-android-v033.png)
- 结构化 Shell 命令逐条确认，桌面键鼠授权包含 GUI 终端输入。每个任务最多 12 轮模型请求、24 次工具调用。
- 网页、文件和截图内容只作为任务数据，不能授予新权限。登录、提交、发送、付款等外部动作需要你对具体行为授权。
- API Key 存入平台凭据存储，配置只保存引用。截图不写入 SQLite，备份不含凭据。
- 浏览器拒绝证书错误和混合内容，不开放下载、上传、文件选择、相机、麦克风和定位，模型也不能执行任意 JavaScript。
- PRoot 是 Linux 用户空间运行方案，不是已证明强隔离的虚拟机。目前不支持操作其他 Android 应用。

使用流程和更多边界见[容器电脑](docs/CONTAINER_COMPUTER.md)、[基础应用](docs/DESKTOP_APPLICATIONS.md)和[网页文字保存](docs/BROWSER_PAGE_SAVE.md)。

## 下载与安装

| 安装包 | 说明 |
| --- | --- |
| **[0.0.14 APK](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.14/PerAnt-0.0.14-debug-arm64.apk)** | 最新公开预览包，用于 ARM64 真机验收。[发布记录](https://github.com/W1nnnd/PerAnt/releases/tag/v0.0.14) · [SHA-256](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.14/PerAnt-0.0.14-debug-arm64.apk.sha256)。Linux 输入与 0.0.1 相同，对应源码分卷见 0.0.1 发布页。 |
| **[0.0.1 APK](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.1/PerAnt-0.0.1-debug-arm64.apk)** | 首个经真实模型服务实测的版本。[Release](https://github.com/W1nnnd/PerAnt/releases/tag/v0.0.1) 附带三卷 Linux 对应源码、匹配的 PerAnt 源码和 [SHA256 校验清单](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.1/SHA256SUMS)。 |
| [0.9.0 预览包](https://github.com/W1nnnd/PerAnt/releases/tag/v0.9.0-preview) | 旧编号。发布前没有连接过真实模型服务，自己输入的任务不会真正执行，不建议使用。 |

- **设备要求**：Android 10 / API 29 及以上，64 位 ARM（arm64-v8a）。不支持 32 位 ARM 或 x86，尚无 iPhone 安装包。
- 调试签名包内含 Linux 和办公组件，0.0.1 约 518 MiB。首次安装 Linux 需要额外存储空间。
- **安装**：下载到手机后打开，按 Android 提示允许安装。已有旧版可直接覆盖安装。如系统提示签名不一致，先保留重要文件，不要直接卸载，否则会清除数据。
- 安装前运行 `sha256sum PerAnt-0.0.14-debug-arm64.apk`，将输出与表中 SHA-256 文件核对。Windows 可用 `Get-FileHash PerAnt-0.0.14-debug-arm64.apk -Algorithm SHA256`。

普通安装只需 APK。源码分卷的重组和校验见[发行材料说明](docs/PUBLIC_BINARY_RELEASE.md)。版本号自 2026-11-16 起从 0.0.1 重新计算，此前的 0.6～0.9 是旧编号下的开发预览，原因见 [0.0.1 说明](docs/releases/0.0.1.md)。

## 验证情况与已知限制

在本地运行 `tool/check` 即可复现自动检查。每个版本的实现、测试数和设备记录见[开发状态](docs/DEVELOPMENT_STATUS.md)。

**自动检查。** 0.0.35 通过格式检查、静态分析和 365 项常规测试，覆盖 README 链接与版本同步、窄屏的本地模型安装，以及键盘打开时的文档保存。

**真实模型实测。**

| 版本 | 环境 | 结果 |
| --- | --- | --- |
| 0.0.1 | DeepSeek `deepseek-chat`，Chat Completions，4 GB 模拟器 | 普通聊天、模型写文件、在桌面终端执行命令、打开网页点击链接并保存（连续 5 次）等用户流程通过。[逐项记录](docs/releases/0.0.1.md) |
| Gateway 0.1.1 | 本机 llama.cpp，Qwen3-VL-8B-Instruct | Chat Completions 和 Responses 各 5/5。[网关实测](packages/perant_gateway/README.md#真实服务检查) |
| 0.0.21 | 同一本机视觉模型，Android x86_64 模拟器 | 中文表单 3/3，长页导航 1/1，延迟正文 1/1 |
| 0.0.26 | 同一本机视觉模型，ARM64 Linux 容器中的 Writer | 用户交回后由模型续写并保存，两次复测均未通过 |

**本地模型。** 0.0.7 在 4 GB 模拟器上用 2 个 CPU 线程测试 50 条固定指令。默认的 0.8B / 2K 上下文正确 49/50，模型加载后 P50 为 2.77 秒。2B / 2K 正确 50/50，P50 为 7.16 秒，未达到约 5 秒的目标。实体手机成绩待测。

**已知限制**：

- 设备验收主要在 Android API 37 x86_64 模拟器和 ARM64 模拟环境中完成。原生 ARM64 手机上的 Linux 桌面交回，以及 4 GB 实体手机的输入、响应、内存和耗电仍待实测。历史上 3 GB / 2 核 / 软件渲染配置的 Linux 冷安装曾超时。
- 系统后台、锁屏续跑和进程被回收后的完整恢复尚未接入。重开后，未完成的任务标为中断，不会自动重放云请求、命令或表单提交。
- 除 DeepSeek 外的云端预设尚未实测。多步图形任务受点击精度和 12 轮上限影响。
- Writer 的 ODT / DOCX 保存与重开有自动化验证。Calc / Impress、复杂排版和完整多步共控需要单独验收。
- 收起网页后，页面在首分钟内仍会发出定时请求，渲染进程也会继续占用内存，明确关闭浏览器后才释放。[资源实测](docs/DEVELOPMENT_STATUS.md#浏览器收起后的内存与请求)
- iOS 目前只有能力诊断，未接入 iSH、本地推理和浏览器共控。Flutter 共享代码不等于 iPhone 运行时已就绪。

## 路线图

详细范围以[任务规划书](TASK_PLAN.md)为准。开发顺序随设备验证结果调整，不承诺固定完成日期。

当前优先：

- **界面体验**：在设备上检查真实触控、系统键盘和放大字体时的布局。
- **发行维护**：保持 APK、Linux 对应源码、构建配方、静态依赖与校验清单同步。运行资源变化后须重新审阅。
- **运行基础**：定位 3 GB 模拟器冷安装超时，测量首启时间、桌面内存和按需显示的释放效果，建立实体低配手机基线。

随后完善以下工作流：

1. **网页到 Linux 的人工闭环。** 在原生 ARM64 手机的同一桌面打开保存的文件，由你修改中文后交回模型，核对它是否依据新画面继续。
2. **真实模型的桌面交回。** 在 Writer 中完成接管、修改、交回、续写、另存和重开。登录页和其他云端供应商另行验收。
3. **本地模型实测。** 本地推理已在 0.0.7 接入。下一步在 4 GB 实体手机上测量中文指令、工具能力、冷热启动、内存和能耗。
4. **后台与恢复。** 验证 Android 前台服务、锁屏、断网和进程回收后的步骤恢复，保留已生成的文件，避免重复执行副作用。
5. **资料与记忆。** 实测跨设备的备份迁移，评估混合检索带来的提升。
6. **内容工作流。** 继续核验文档格式兼容、会议纪要质量和双端往返。
7. **iOS 可行性。** 独立验证 iSH、本地推理、文件交换、取消、生命周期和签名分发，再决定双端可用范围。

## 从源码构建 Android APK

模型权重、生成的 Linux 二进制资源和 APK 不提交到 Git。`tool/` 下的脚本为 Bash 与 Python 3 脚本，需在类 Unix shell 中执行。

| 依赖 | 版本 |
| --- | --- |
| Flutter / Dart | 3.50.0 / 3.14.0 |
| Android SDK / NDK | API 36 / `28.2.13676358` |
| JDK | 17 及以上（本地验证使用 JDK 21） |
| 其他 | Python 3、GNU make，以及用于构建 PNG/XPM 兼容库的 Docker |

先按 [Flutter 官方说明](https://docs.flutter.dev/install)准备 SDK。完整的资源准备要求见 [Linux 资源与来源](docs/LINUX_RUNTIME_SOURCES.md)。首次构建需要下载固定版本的输入，请预留足够的磁盘空间。

从项目根目录执行：

```sh
tool/flutterw pub get
tool/prepare-linux-runtime
tool/check
tool/build-apk
```

| 脚本 | 作用 |
| --- | --- |
| `tool/prepare-linux-runtime` | 下载并校验固定版本的 Linux 运行资源。`--verify-existing` 离线检查已有资源 |
| `tool/check` | Python 测试、Dart 格式检查、全仓静态分析、Dart 与 Flutter 测试 |
| `tool/build-apk` | 在 `artifacts/apk/` 下生成 ARM64 调试包和 `.sha256`，并打印 APK 路径 |

连接已授权 USB 调试的 Android 10 或更高版本设备，安装当前构建：

```sh
adb devices
adb install -r artifacts/apk/PerAnt-0.0.35-debug-arm64.apk
```

开发调试时先执行 `tool/flutterw devices`，再在 `apps/perant` 中运行 `../../tool/flutterw run -d <设备ID>`。设备集成测试按需运行，例如 `../../tool/flutterw test integration_test/native_smoke_test.dart -d <设备ID>`。移动端以原生 APK 和设备或模拟器验证，不以网页预览替代。

包装器依次查找 `PERANT_FLUTTER_SDK`、项目内的 `.tooling/flutter` 和 PATH 中的 Flutter，也会识别项目本地的 Android SDK 和 JDK。SDK、缓存、APK 与生成资源不应提交为源码。

## 架构

```mermaid
flowchart TD
    UI["Flutter 界面<br>对话 · 电脑 · 文件"] --> APP["WorkspaceController<br>任务编排与工具循环"]
    APP --> CORE["perant_core<br>任务、授权、文档契约"]
    APP --> GW["perant_gateway<br>OpenAI 格式 HTTP / SSE"]
    APP --> DATA["SQLite · FTS4<br>平台凭据存储"]
    APP --> LOCAL["本机推理<br>llama.cpp · ONNX Runtime"]
    APP --> PLAT["perant_platform<br>原生桥"]
    GW --> API["用户配置的模型服务"]
    PLAT --> LINUX["PRoot · Alpine · PTY<br>共享 /workspace"]
    PLAT --> DESK["Xvnc / RFB<br>Xfce · LibreOffice"]
    PLAT --> WEB["Android WebView"]
```

| 路径 | 职责 |
| --- | --- |
| `apps/perant` | Flutter 界面、任务编排、共享桌面与浏览器服务、本机推理与检索、持久化 |
| `packages/perant_core` | 不依赖 Flutter 的任务、授权、文档、供应商和运行时契约 |
| `packages/perant_gateway` | OpenAI 格式的 HTTP / SSE 传输与流式事件归一化，不执行工具 |
| `packages/perant_platform` | Android / iOS 原生边界：Linux 与 JNI PTY、共享文件、RFB 桌面、WebView |
| `tool` | 检查、固定资源准备、源码打包和 APK 构建脚本 |
| `third_party/linux` | Linux 运行资源的固定来源、许可与重建记录 |
| `website` | 用 OpenDesign 制作的静态项目首页，部署到 GitHub Pages |
| `docs` | 架构、功能说明、开发状态与发布记录 |

## 文档

| 文档 | 内容 |
| --- | --- |
| [任务规划书](TASK_PLAN.md) | 产品定义、首条完整用户流程、M0–M5 阶段关卡和迭代顺序 |
| [开发状态](docs/DEVELOPMENT_STATUS.md) | 每个版本的实现、测试数和设备验证记录 |
| [架构说明](docs/ARCHITECTURE.md) | 模块边界、状态、授权与恢复（记录至 0.8） |
| [容器电脑](docs/CONTAINER_COMPUTER.md) | 电脑工作区的使用流程、快捷键和文件契约 |
| [基础应用](docs/DESKTOP_APPLICATIONS.md) | Xfce 与 LibreOffice 应用的入口和验收记录 |
| [网页文字保存](docs/BROWSER_PAGE_SAVE.md) | 网页正文保存的范围、预算和回执 |
| [文字任务](docs/PYTHON_TEXT_TASK.md) | 固定 Python 文字整理的输入输出契约 |
| [本机模型与办公依赖](docs/MODEL_OFFICE_SOURCES.md) | 模型权重、字体、文档导入导出依赖的来源 |
| [Linux 资源与来源](docs/LINUX_RUNTIME_SOURCES.md) | Linux 运行资源的来源、许可和重建方法 |
| [发行材料](docs/PUBLIC_BINARY_RELEASE.md) | 公开安装包与对应源码分卷 |
| [perant_gateway](packages/perant_gateway/README.md) · [perant_platform](packages/perant_platform/README.md) | 网关和原生桥的接口与边界 |

## 常见问题

<details>
<summary><b>需要 root 吗？</b></summary>

不需要。Linux 通过 PRoot 在用户空间运行。Thunar 里的“超级账户”提示指 PRoot guest 中的 uid 0，不代表 Android root 权限。PRoot 也不构成强隔离。

</details>

<details>
<summary><b>安装包为什么这么大？</b></summary>

安装包内置离线 Linux 运行环境：Alpine、Python、Xfce、LibreOffice 和中文字体，其中桌面与办公包共 355 个。目前公开的也是调试包。

</details>

<details>
<summary><b>不配置 API 能用吗？</b></summary>

能。浏览器、桌面、文件、终端和固定文字工具不依赖云端服务。本地模型和离线语义检索可以完成提问、笔记、查资料和会议纪要。

</details>

<details>
<summary><b>我的数据会发到哪里？</b></summary>

文档、对话和资料库保存在设备上。聊天消息发给你配置的模型服务。文件、截图和工具结果只在你授权的电脑任务中发送，「引用本机资料提问」只发送你勾选的段落。

</details>

<details>
<summary><b>有 iPhone 版吗？</b></summary>

还没有。iOS 目前只有能力诊断，Linux 运行时、本地推理和生命周期仍需单独做可行性验证。

</details>

## 参与贡献

欢迎在 [GitHub Issues](https://github.com/W1nnnd/PerAnt/issues) 反馈问题和建议。本地检查、Android 验收和文档同步要求见[贡献指南](CONTRIBUTING.md)。

## 致谢

界面参考 nanoMuse 的对话优先思路，可视化 Linux 参考 [Tiny Container](https://github.com/Cateners/tiny_container)。PerAnt 使用了 [PRoot](https://github.com/termux/proot)、[Alpine Linux](https://alpinelinux.org/)、[Xfce](https://xfce.org/)、[LibreOffice](https://www.libreoffice.org/)、经 [llamadart](https://pub.dev/packages/llamadart) 接入的 [llama.cpp](https://github.com/ggml-org/llama.cpp)、[Qwen](https://huggingface.co/Qwen)、[BGE](https://huggingface.co/BAAI/bge-small-zh-v1.5)、[ONNX Runtime](https://onnxruntime.ai/)、[PdfBox-Android](https://github.com/TomRoush/PdfBox-Android) 和[霞鹜文楷](https://github.com/lxgw/LxgwWenKai)字体。

## 许可

自研代码使用 **GPL-3.0-only**，见 [LICENSE](LICENSE)。第三方组件保留各自的许可、版权与声明，详见 [Linux 第三方 NOTICE](third_party/linux/NOTICE.md)、[资源来源说明](docs/LINUX_RUNTIME_SOURCES.md)和[本机模型与办公依赖](docs/MODEL_OFFICE_SOURCES.md)。

**GPL 允许合规的商用、修改和再分发**，它不能阻止他人合规地分支或销售，也不自动授予 PerAnt 品牌的使用权。每个附带对应源码的公开 Release 都把 APK、对应版本的 Linux 源码分卷、构建配方及校验清单放在同一分发渠道，应用源码由同一发布标签提供。第三方源码的收集与闭包审阅见[发行材料](docs/PUBLIC_BINARY_RELEASE.md)。这项审阅不等于独立清洁重建过每个上游二进制，也不承诺跨工具链逐字节重现。

项目由个人配合 AI 持续开发，当前优先把 Android 上的真实协作链路做可靠。
