<!-- Keep README.md (English) and README.zh-CN.md (简体中文) in sync when either changes. -->

<p align="center">
  <img src="apps/perant/assets/branding/perant-launcher-icon-1024.png" alt="PerAnt app icon" width="96">
</p>

<h1 align="center">PerAnt</h1>

<p align="center">
  <b>English</b> · <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  A conversation-first personal agent workspace for Android phones.<br>
  You and the model share one local “computer” to read, run Linux tools and edit files, then bring the results back to the chat.
</p>

<p align="center">
  <a href="https://github.com/W1nnnd/PerAnt/releases"><img alt="Latest release" src="https://img.shields.io/github/v/release/W1nnnd/PerAnt?include_prereleases&label=release"></a>
  <img alt="Android 10+ arm64" src="https://img.shields.io/badge/Android-10%2B%20arm64-3DDC84?logo=android&logoColor=white">
  <img alt="Flutter 3.50" src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white">
  <a href="LICENSE"><img alt="GPL-3.0-only" src="https://img.shields.io/badge/license-GPL--3.0--only-blue"></a>
</p>

<p align="center">
  <a href="https://w1nnnd.github.io/PerAnt/">Website</a> ·
  <a href="#download-and-install">Download</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="docs/DEVELOPMENT_STATUS.md">Development status</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

> [!NOTE]
> PerAnt is an early development preview. The source is at **0.0.35+2044**, and implementation and testing focus on **Android ARM64**. The newest public package is the 0.0.14 real-device acceptance build, and 0.0.1 is the newest one published with complete corresponding source. Some features below arrived in 0.0.15 or later and require [building from source](#build-from-source). The app interface and most project documents are currently in Simplified Chinese.

<details>
<summary><b>Table of contents</b></summary>

- [Overview](#overview)
- [Quick start](#quick-start)
- [Screenshots](#screenshots)
- [Features](#features)
- [Privacy and permissions](#privacy-and-permissions)
- [Download and install](#download-and-install)
- [Verification and known limitations](#verification-and-known-limitations)
- [Roadmap](#roadmap)
- [Build from source](#build-from-source)
- [Architecture](#architecture)
- [Documentation](#documentation)
- [FAQ](#faq)
- [Contributing](#contributing)
- [Acknowledgements](#acknowledgements)
- [License](#license)

</details>

## Overview

PerAnt turns a phone into a computer that you and a model use together. The assistant is called 小蚁 (Xiaoyi, “little ant”). Chat is the main entry point, and ordinary chat never touches the computer. To hand over a task, type it, tap the computer button next to the input box (「用电脑做这件事」, “use the computer for this”) and confirm the authorization. Only then can the model browse, run commands, operate the desktop and read or write files inside the app's Linux workspace. You can take over at any time and hand control back when you are done.

Flutter provides the shared interface and business logic, and native components connect Linux, the graphical desktop and the browser. Complex tasks use an OpenAI-compatible API that you configure yourself. Library search, meeting minutes and other basic work can also run offline on an on-device model. The conversation-first layout takes cues from nanoMuse, and the visual Linux desktop takes cues from [Tiny Container](https://github.com/Cateners/tiny_container).

## Quick start

1. Install the [public Android preview](#download-and-install) on an Android 10 or newer ARM64 phone, or [build the current source](#build-from-source).
2. Choose a model service and enter its API key during setup. If you skip setup, open 「模型与偏好设置」 (model and preference settings) from the chat menu when you are ready.
3. Send a short message such as `Reply with OK` to confirm you receive a reply. For a computer task, write what you want done, tap 「用电脑做这件事」 (use the computer for this), then review and confirm the authorization.

The 「电脑」 (Computer) tab opens the workspace, including the offline Linux installation on a supported device. The 「文件」 (Files) tab lets you create or import documents.

## Screenshots

Unedited screenshots of the regular APK on an Android emulator. The lists contain sample material created or imported during acceptance tests. Versions and sources are recorded in the [screenshot notes](docs/images/README.md).

<table>
  <tr>
    <th>Chat home · 0.0.27</th>
    <th>Computer workspace · 0.0.27</th>
    <th>Document library · 0.0.28</th>
  </tr>
  <tr>
    <td><a href="docs/images/home-android-v027.png"><img src="docs/images/home-android-v027.png" alt="Xiaoyi greeting, conversation starters and the input box" width="220"></a></td>
    <td><a href="docs/images/computer-android-v027.png"><img src="docs/images/computer-android-v027.png" alt="Browser and work files listed above the Linux device notice" width="220"></a></td>
    <td><a href="docs/images/files-android-v028.png"><img src="docs/images/files-android-v028.png" alt="Local documents with create and import actions and a sample list" width="220"></a></td>
  </tr>
  <tr>
    <th>Task history · 0.0.29</th>
    <th>Work files · 0.0.30</th>
    <th>Model settings · 0.0.31</th>
  </tr>
  <tr>
    <td><a href="docs/images/tasks-android-v029.png"><img src="docs/images/tasks-android-v029.png" alt="Task history with the read web excerpt action" width="220"></a></td>
    <td><a href="docs/images/work-files-android-v030.png"><img src="docs/images/work-files-android-v030.png" alt="Work files listing saved excerpts by page title" width="220"></a></td>
    <td><a href="docs/images/model-settings-android-v031.png"><img src="docs/images/model-settings-android-v031.png" alt="Active model and verification actions above the editable profile" width="220"></a></td>
  </tr>
</table>

## Features

### Chat and models

- Multiple conversations, task progress, step-by-step operation records and user takeover. Task cards show how many files were saved and how many times text was sent. Task history lists tasks by the title of the page they saved.
- The first-run setup can be skipped. Eight presets are built in: OpenAI, Claude, Gemini, DeepSeek, Qwen / Bailian, Kimi, GLM / Zhipu and MiniMax. You can also define any OpenAI-compatible service with its own endpoint, protocol (Chat Completions or Responses), model and sampling parameters.
- Fetch the model list from the current service or enter an ID by hand, then save and switch between several profiles. The connection test sends a fixed short prompt, and the tool test checks a two-turn tool call round trip. The top of 「模型与偏好设置」 (model and preference settings) shows the active model, protocol and verification result. A profile you are editing takes over only after you choose 「保存并启用」 (save and enable).
- 「引用本机资料提问」 (ask with local sources) previews up to five passages or memories. Only the passages you select are sent to the configured model.

### A Linux computer on your phone

- Bundles PRoot, Alpine 3.24.4 (aarch64) and Python 3.14.10, installed offline from the APK on first use. You get a real PTY terminal and a shared `/workspace`, with actual output, exit codes, cancellation and timeouts.
- An Xfce desktop with Thunar, Mousepad, a terminal and LibreOffice Writer / Calc / Impress, each started on demand. Dark windows, a narrow-screen panel and large buttons are tuned for touch.
- You and the model share the same desktop session. The model drives the keyboard and mouse from screenshot coordinates. You can take over, make changes and hand back, and the model continues from the fresh screen. Leaving the viewer stops frame capture and frees the images, while Linux apps keep running.
- On devices that cannot run Linux, such as x86_64 emulators, the computer page explains why, and the browser and work files remain available.

### Native browser and web excerpts

- Built on the native Android WebView. The address uses a full row, and the bottom toolbar groups back, forward, 「保存网页文字」 (save page text) and the last save receipt. When the network is down or certificate validation fails, 「重试」 (retry) reloads the original URL. [Android browser screenshot](docs/images/browser-android-v032.png)
- 「保存网页文字」 (save page text) and the model tool `browser_save_page` write the body text, source, save time and truncation note to a new Markdown file, within a 256 KiB budget. Saving never overwrites an existing file and never stops a running desktop.
- Open excerpts by page title from 「电脑 → 工作文件」 (Computer → Work files), which checks whether the content still matches what was saved. After saving from a running Linux desktop, 「返回桌面并定位」 (back to desktop and locate) selects the file in Thunar so you can edit it in Mousepad.
- In 「任务记录」 (task history), 「阅读网页摘录」 (read web excerpt) opens the excerpt offline, with an edit mode when needed. If a save is interrupted, you can verify what was written from Xiaoyi's task or from Work files.

### Files, library and memory

- 「文件 → 文档资料」 (Files → Documents) creates or imports TXT, Markdown, DOCX and text-based PDF. The editor keeps Edit, Preview and Save visible while you work. Confirm a revision to export it as PDF from the bottom bar. Revision history, diffs and offline Word export are in the document menu. [Android editor screenshot](docs/images/document-editor-android-v034.png)
- Chinese keyword search uses SQLite FTS4, and tapping a hit opens the matching revision with the text selected. Optional offline semantic search uses a BGE Chinese model of about 24.1 MB, downloaded or imported from 「文件 → 资料备份与诊断 → 离线语义检索」.
- 「资料备份与诊断 → 长期记忆」 (long-term memory) lets you view, edit and delete preferences extracted on the device, or pause extraction.
- A workspace backup includes documents with their history, conversations, tasks, preferences and memories. It never includes credentials.
- 「电脑工作区」 (computer workspace) offers shared file browsing, UTF-8 editing, SHA-256 conflict detection and Markdown preview.

### On-device models and content output

- In 「模型与偏好设置 → 本地中文模型」 (Model and preference settings → Local Chinese model), download or import Qwen3.5 0.8B / 2B (GGUF Q4_K_M). Downloads can resume. Once size and SHA-256 are verified, choose a 2K or 4K context and load the model to run it offline on the CPU with llama.cpp. Use the bottom bar to answer or stop. Library lookups and note creation require your confirmation. [Android offline model screenshot](docs/images/local-model-android-v035.png)
- Meeting minutes take 1–5 sources totalling up to 20,000 characters, summarise them in segments and then combine the results. The minutes quote only original sentences, and every quote cites its source revision and character offsets. Finished segments are saved, so after an interruption you reopen the sources, load the same model and continue.
- The editor can polish a selection of 1–320 characters and shows a character-level diff.
- A confirmed document can become an editable course outline and export to a PPTX that stays editable in PowerPoint. It can also become static HTML that you edit and preview offline in the Android workspace.
- Before installing Linux or a local model, the app shows the space budget and, on Android, the free space on the app's partition.

## Privacy and permissions

- Ordinary chat gets no access to files, screenshots, keyboard or mouse. Each computer task is authorized separately. Before sending, the sheet shows the service, model, complete request URL, data scope and full message. 「改一改再发」 (edit before sending) returns to the draft. [Android authorization screenshot](docs/images/authorization-android-v033.png)
- Structured shell commands are confirmed one by one. Desktop keyboard and mouse authorization covers typing into GUI terminals. Each task allows at most 12 model requests and 24 tool calls.
- Web pages, files and screenshots are treated as task data and cannot grant new permissions. Logging in, submitting, sending, paying and similar external actions need your explicit authorization.
- API keys live in the platform credential store, and profiles keep only a reference. Screenshots are not written to SQLite, and backups never include credentials.
- The browser rejects certificate errors and mixed content. Downloads, uploads, file pickers, camera, microphone and location are disabled, and the model cannot run arbitrary JavaScript.
- PRoot is a user-space Linux runtime, not a virtual machine with proven strong isolation. PerAnt does not operate other Android apps.

The workflow and further boundaries are described in [Container computer](docs/CONTAINER_COMPUTER.md), [Desktop applications](docs/DESKTOP_APPLICATIONS.md) and [Saving web page text](docs/BROWSER_PAGE_SAVE.md) (Chinese).

## Download and install

| Package | Notes |
| --- | --- |
| **[0.0.14 APK](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.14/PerAnt-0.0.14-debug-arm64.apk)** | Latest public preview for ARM64 device testing. [Release notes](https://github.com/W1nnnd/PerAnt/releases/tag/v0.0.14) · [SHA-256](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.14/PerAnt-0.0.14-debug-arm64.apk.sha256). Its Linux inputs match 0.0.1, which has the corresponding source volumes. |
| **[0.0.1 APK](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.1/PerAnt-0.0.1-debug-arm64.apk)** | The first release tested against a real model service. [The release](https://github.com/W1nnnd/PerAnt/releases/tag/v0.0.1) ships three Linux corresponding-source volumes, the matching PerAnt source and a [SHA256 manifest](https://github.com/W1nnnd/PerAnt/releases/download/v0.0.1/SHA256SUMS). |
| [0.9.0 preview](https://github.com/W1nnnd/PerAnt/releases/tag/v0.9.0-preview) | Old numbering. It was never connected to a real model service before release, and typed tasks do not actually run. Not recommended. |

- **Requirements**: Android 10 / API 29 or later on 64-bit ARM (arm64-v8a). 32-bit ARM, x86 and iPhone are not supported.
- The debug-signed package bundles Linux and office components and was about 518 MiB for 0.0.1. Leave extra storage for first-time Linux setup.
- **Install**: open the downloaded APK on the phone and allow installation when Android asks. Existing versions can be upgraded in place. If Android reports a signature mismatch, back up important files first and do not uninstall, because uninstalling erases app data.
- Before installing, compare `sha256sum PerAnt-0.0.14-debug-arm64.apk` with the linked SHA-256 file. On Windows, use `Get-FileHash PerAnt-0.0.14-debug-arm64.apk -Algorithm SHA256`.

A normal install needs only the APK. Reassembling and verifying the source volumes is covered in [release materials](docs/PUBLIC_BINARY_RELEASE.md). Version numbers restarted at 0.0.1 on 2026-11-16; 0.6–0.9 were development previews under the old numbering, as explained in the [0.0.1 notes](docs/releases/0.0.1.md).

## Verification and known limitations

Run `tool/check` locally to reproduce the automated checks. Each version's implementation, test counts and device records are in [Development status](docs/DEVELOPMENT_STATUS.md).

**Automated checks.** For 0.0.35, formatting, static analysis and 365 regular tests pass. The checks cover README links, version alignment, local model setup on a narrow screen, and document saving with the keyboard open.

**Real-model testing.**

| Version | Environment | Result |
| --- | --- | --- |
| 0.0.1 | DeepSeek `deepseek-chat`, Chat Completions, 4 GB emulator | User flows passed, including chat, model file writes, running commands in the desktop terminal, and opening a page, clicking a link and saving it (5 runs in a row). [Detailed record](docs/releases/0.0.1.md) |
| Gateway 0.1.1 | Local llama.cpp, Qwen3-VL-8B-Instruct | 5/5 on both Chat Completions and Responses. [Gateway check](packages/perant_gateway/README.md#真实服务检查) |
| 0.0.21 | Same local vision model, Android x86_64 emulator | Chinese form 3/3, long-page navigation 1/1, delayed content 1/1 |
| 0.0.26 | Same local vision model, Writer in an ARM64 Linux container | Model continuing and saving after a user handback: both reruns failed |

**On-device model.** In 0.0.7, a 4 GB emulator ran 50 fixed instructions on 2 CPU threads. The default 0.8B model with a 2K context got 49/50 right, with a P50 of 2.77 s once loaded. The 2B model with a 2K context got 50/50, with a P50 of 7.16 s, which misses the target of about 5 seconds. Results on physical phones are still pending.

**Known limitations**:

- Device acceptance has mostly run on Android API 37 x86_64 emulators and an ARM64 emulated environment. Desktop handback on a native ARM64 phone, and input, response time, memory and battery on a physical 4 GB phone, are still untested. A cold Linux install once timed out on a historical 3 GB / 2-core / software-rendering configuration.
- System background execution, continuing while locked, and full recovery after the process is killed are not implemented yet. After reopening, unfinished tasks are marked interrupted, and cloud requests, commands and form submissions are never replayed automatically.
- Cloud presets other than DeepSeek have not been tested. Multi-step GUI tasks are limited by click accuracy and the 12-round cap.
- Writer saves and reopens ODT / DOCX in automated tests. Calc / Impress, complex layouts and full multi-step co-control need separate acceptance.
- After the browser is collapsed, the page keeps sending its timed requests for about the first minute and the renderer process keeps its memory until you close the browser explicitly. [Measurements](docs/DEVELOPMENT_STATUS.md#浏览器收起后的内存与请求)
- iOS has capability diagnostics only, with no iSH, on-device inference or browser co-control yet. Sharing Flutter code does not mean the iPhone runtime is ready.

## Roadmap

The [project plan](TASK_PLAN.md) defines the detailed scope. The order follows device results, and there are no fixed dates.

Current priorities:

- **Interface**: check layouts on devices with real touch input, the system keyboard and enlarged fonts.
- **Release upkeep**: keep the APK, Linux corresponding source, build recipes, static dependencies and checksum manifests in step. Runtime resource changes need a fresh review.
- **Runtime groundwork**: find the cause of the 3 GB emulator cold-install timeout, measure first launch, desktop memory and how much on-demand display frees, and set a baseline on a physical low-end phone.

Workflows that follow:

1. **Web to Linux, by hand.** On a native ARM64 phone, open a saved file in the same desktop, edit some Chinese text, hand back to the model and check that it continues from the new screen.
2. **Desktop handback with real models.** In Writer, complete takeover, edit, handback, continuation, save-as and reopen. Login pages and other cloud providers are accepted separately.
3. **On-device model on hardware.** On-device inference landed in 0.0.7. Next, measure Chinese instructions, tool use, cold and warm starts, memory and power on a physical 4 GB phone.
4. **Background and recovery.** Verify step recovery with an Android foreground service, screen lock, network loss and process kills, keeping generated files and avoiding repeated side effects.
5. **Library and memory.** Test backup migration across devices and measure what hybrid search adds.
6. **Content workflows.** Keep checking document format compatibility, meeting-minutes quality and round trips between platforms.
7. **iOS feasibility.** Validate iSH, on-device inference, file exchange, cancellation, lifecycle and signed distribution separately before deciding what runs on both platforms.

## Build from source

Model weights, generated Linux binaries and APKs are not committed. Scripts under `tool/` are Bash and Python 3 scripts and need a Unix-like shell.

| Dependency | Version |
| --- | --- |
| Flutter / Dart | 3.50.0 / 3.14.0 |
| Android SDK / NDK | API 36 / `28.2.13676358` |
| JDK | 17 or later (JDK 21 used locally) |
| Other | Python 3, GNU make, and Docker for building the PNG/XPM compatibility libraries |

Set up the SDK following the [official Flutter guide](https://docs.flutter.dev/install). Full resource requirements are in [Linux runtime sources](docs/LINUX_RUNTIME_SOURCES.md). The first build downloads pinned inputs, so leave plenty of disk space.

From the repository root:

```sh
tool/flutterw pub get
tool/prepare-linux-runtime
tool/check
tool/build-apk
```

| Script | Purpose |
| --- | --- |
| `tool/prepare-linux-runtime` | Downloads and verifies the pinned Linux runtime resources. `--verify-existing` checks existing resources offline |
| `tool/check` | Python tests, Dart formatting, workspace-wide static analysis, and Dart and Flutter tests |
| `tool/build-apk` | Builds the ARM64 debug APK and its `.sha256` under `artifacts/apk/` and prints the APK path |

Install the build on a USB-debugging-enabled device running Android 10 or later:

```sh
adb devices
adb install -r artifacts/apk/PerAnt-0.0.35-debug-arm64.apk
```

For development, run `tool/flutterw devices`, then `../../tool/flutterw run -d <device-id>` inside `apps/perant`. Device integration tests run on demand, for example `../../tool/flutterw test integration_test/native_smoke_test.dart -d <device-id>`. Mobile behaviour is verified with the native APK on a device or emulator, never with a web preview.

The wrappers look for `PERANT_FLUTTER_SDK`, then `.tooling/flutter` in the project, then Flutter on PATH, and they also pick up a project-local Android SDK and JDK. SDKs, caches, APKs and generated resources do not belong in source control.

## Architecture

```mermaid
flowchart TD
    UI["Flutter UI<br>Chat · Computer · Files"] --> APP["WorkspaceController<br>task orchestration and tool loop"]
    APP --> CORE["perant_core<br>task, authorization and document contracts"]
    APP --> GW["perant_gateway<br>OpenAI-format HTTP / SSE"]
    APP --> DATA["SQLite · FTS4<br>platform credential store"]
    APP --> LOCAL["On-device inference<br>llama.cpp · ONNX Runtime"]
    APP --> PLAT["perant_platform<br>native bridge"]
    GW --> API["Model service you configure"]
    PLAT --> LINUX["PRoot · Alpine · PTY<br>shared /workspace"]
    PLAT --> DESK["Xvnc / RFB<br>Xfce · LibreOffice"]
    PLAT --> WEB["Android WebView"]
```

| Path | Responsibility |
| --- | --- |
| `apps/perant` | Flutter UI, task orchestration, shared desktop and browser services, on-device inference and search, persistence |
| `packages/perant_core` | Flutter-free contracts for tasks, authorization, documents, providers and runtimes |
| `packages/perant_gateway` | OpenAI-format HTTP / SSE transport and stream event normalization; never executes tools |
| `packages/perant_platform` | Android / iOS native boundary: Linux and JNI PTY, shared files, RFB desktop, WebView |
| `tool` | Checks, pinned resource preparation, source packaging and APK build scripts |
| `third_party/linux` | Pinned sources, licenses and rebuild records for the Linux runtime |
| `website` | Static project website made with OpenDesign and deployed to GitHub Pages |
| `docs` | Architecture, feature notes, development status and release notes |

## Documentation

The documents below are in Simplified Chinese.

| Document | Contents |
| --- | --- |
| [Project plan](TASK_PLAN.md) | Product definition, the first complete user flow, M0–M5 milestones and iteration order |
| [Development status](docs/DEVELOPMENT_STATUS.md) | Implementation, test counts and device records for every version |
| [Architecture](docs/ARCHITECTURE.md) | Module boundaries, state, authorization and recovery (as of 0.8) |
| [Container computer](docs/CONTAINER_COMPUTER.md) | Computer workspace workflow, shortcuts and file contract |
| [Desktop applications](docs/DESKTOP_APPLICATIONS.md) | Xfce and LibreOffice entry points and acceptance records |
| [Saving web page text](docs/BROWSER_PAGE_SAVE.md) | Scope, budget and receipts for saved page text |
| [Text task](docs/PYTHON_TEXT_TASK.md) | Input and output contract of the fixed Python text cleanup |
| [On-device model and office dependencies](docs/MODEL_OFFICE_SOURCES.md) | Sources of model weights, fonts and document import/export dependencies |
| [Linux runtime sources](docs/LINUX_RUNTIME_SOURCES.md) | Sources, licenses and rebuild steps for the Linux runtime |
| [Release materials](docs/PUBLIC_BINARY_RELEASE.md) | Public packages and their corresponding-source volumes |
| [perant_gateway](packages/perant_gateway/README.md) · [perant_platform](packages/perant_platform/README.md) | Interfaces and boundaries of the gateway and native bridge |

## FAQ

<details>
<summary><b>Does it need root?</b></summary>

No. Linux runs in user space through PRoot. The “super user” notice in Thunar refers to uid 0 inside the PRoot guest, not Android root. PRoot is not strong isolation either.

</details>

<details>
<summary><b>Why is the APK so large?</b></summary>

It bundles the offline Linux runtime: Alpine, Python, Xfce, LibreOffice and Chinese fonts, including 355 desktop and office packages. The published package is also a debug build.

</details>

<details>
<summary><b>Can I use it without an API key?</b></summary>

Yes. The browser, desktop, files, terminal and fixed text tools work without a cloud service. The on-device model and offline semantic search cover questions, notes, library lookups and meeting minutes.

</details>

<details>
<summary><b>Where does my data go?</b></summary>

Documents, conversations and the library stay on the device. Chat messages go to the model service you configure. Files, screenshots and tool results are sent only for a computer task you authorize, and 「引用本机资料提问」 sends only the passages you select.

</details>

<details>
<summary><b>Is there an iPhone version?</b></summary>

Not yet. iOS has capability diagnostics only, and the Linux runtime, on-device inference and lifecycle still need a separate feasibility study.

</details>

## Contributing

Report bugs or suggestions in [GitHub Issues](https://github.com/W1nnnd/PerAnt/issues). See the [contribution guide](CONTRIBUTING.md) for the local check, Android verification and documentation requirements.

## Acknowledgements

The interface takes cues from nanoMuse, and the visual Linux desktop from [Tiny Container](https://github.com/Cateners/tiny_container). PerAnt builds on [PRoot](https://github.com/termux/proot), [Alpine Linux](https://alpinelinux.org/), [Xfce](https://xfce.org/), [LibreOffice](https://www.libreoffice.org/), [llama.cpp](https://github.com/ggml-org/llama.cpp) through [llamadart](https://pub.dev/packages/llamadart), [Qwen](https://huggingface.co/Qwen), [BGE](https://huggingface.co/BAAI/bge-small-zh-v1.5), [ONNX Runtime](https://onnxruntime.ai/), [PdfBox-Android](https://github.com/TomRoush/PdfBox-Android) and the [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) font.

## License

PerAnt's own code is licensed under **GPL-3.0-only**; see [LICENSE](LICENSE). Third-party components keep their own licenses, copyrights and notices, listed in the [Linux third-party NOTICE](third_party/linux/NOTICE.md), [Linux runtime sources](docs/LINUX_RUNTIME_SOURCES.md) and [On-device model and office dependencies](docs/MODEL_OFFICE_SOURCES.md).

**The GPL permits compliant commercial use, modification and redistribution.** It cannot stop others from forking or selling compliant copies, and it grants no right to the PerAnt brand. Every public release that ships corresponding source places the APK, the matching Linux source volumes, build recipes and checksum manifests in the same channel, and the app source comes from the same release tag. Third-party source collection and closure review are described in [release materials](docs/PUBLIC_BINARY_RELEASE.md). That review is not an independent clean rebuild of every upstream binary and does not promise byte-for-byte reproducibility across toolchains.

PerAnt is developed by one person working with AI, and the current focus is making real collaboration on Android reliable.
