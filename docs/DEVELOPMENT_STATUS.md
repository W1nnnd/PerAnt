# 开发状态

## 0.0.25+2034 · 浏览器加载失败与重试

在 0.0.24 的普通 APK 中，从 IANA 文档打开过期证书网址，地址栏和错误提示已经更新，页面仍显示 IANA 的标题、正文和链接。0.0.25 在主页面请求未取得文档时收起旧内容，显示错误原因和「重试」。重试打开上次失败的网址。服务器实际返回的 HTTP 错误文档仍可阅读。

### 公网与断网验收

Android API 37 x86_64 模拟器使用双核，系统报告内存 4,007,052 KiB，WebView 为 145.0.7632.218。普通包从 0.0.24 覆盖升级后，过期证书页已看不到上一个站点的标题和正文，保存按钮禁用。开启飞行模式后打开新网址，显示“无法解析网页地址，请检查网址或网络。”恢复网络并点「重试」，同一网址显示 IANA 正文，保存按钮恢复可用。回环站点返回的 404 页面仍能看到服务端给出的文档迁移说明。升级前后的 12 份摘录、任务、消息与操作记录逐项一致。

公网用例在同一个 Android WebView 会话先读 IANA 的示例域名说明，再访问 badssl 的过期证书样例，最后读 RFC 2606。用例检查两份正文的来源网址、内容片段，以及证书错误时读取正文返回的 `page_not_ready`。[IANA 文档](https://www.iana.org/help/example-domains) · [badssl 证书样例](https://badssl.com/) · [RFC 2606](https://www.rfc-editor.org/rfc/rfc2606.html)

原生接口分别读回 1,282 和 7,031 个字符，实际来源网址均与请求一致。本机设备记录位于 `artifacts/browser-https-025/regular-025-final.json` 和 `test-025-final.json`。4 GB 实体手机上的资源与耗电仍待测量。

默认测试使用本机页面。要复测公网用例，在 `apps/perant` 目录将 `ANDROID_SERIAL` 设为已联网的测试设备 ID，运行以下命令。

```sh
../../tool/flutterw test integration_test/computer_browser_test.dart -d "$ANDROID_SERIAL" --dart-define=PERANT_PUBLIC_HTTPS=true
```

`tool/check` 通过 15 项 Python、41 项核心与网关、300 项应用与平台测试，2 项可选截图跳过。129 个 Dart 文件格式一致，静态分析通过。Android 插件的 73 项 JVM 测试通过。已安装的普通 x86_64 APK 的 SHA-256 为 `3dc5a32c0f691e0c35062fa92842efc1dd153050cac5fe8957c0d704b803b8d6`。本机构建的 ARM64 调试包为 572,169,906 字节，版本码 2034，最低 API 29，v2 签名已验证，SHA-256 为 `4c9b7753185855776a0647f1687de122b3a9af42761f785407e8f57e578658b5`。

## 0.0.24+2033 · 电脑页按设备能力显示入口

0.0.23 的 x86_64 电脑页同时显示「当前平台暂不支持 Linux」与「点击查看 Linux 桌面」。0.0.24 直接显示设备报告的原因，收起不可用的桌面和终端入口。浏览器与工作文件各占一栏。设备能力读取失败时可以点「重新检查设备能力」。7 项电脑页组件测试覆盖窄屏、大字体、入口和控制权。

在飞行模式的 API 37 x86_64 模拟器上覆盖安装 0.0.24，从「电脑 → 浏览器」打开回环测试页一次并确认页面标题。关闭浏览器后，从「电脑 → 工作文件」打开一份升级前的 261 字节摘录，编辑器中的正文与原文件 SHA-256 吻合。12 份摘录、任务、消息和操作记录逐项相同。本机证据在 `artifacts/workspace-024/verification.json`。

这台模拟器上的 Gboard 17.2 初次切换到拼音时提示等待语言包，网页收到 `huiyi` 五个字母。停止 PerAnt，由 Gboard 联网准备词库，再恢复飞行模式。重新打开测试页，在屏幕键盘敲入 `huiyi`、`ziliao`，依次点选「会议」「资料」。长按全选后点选「周报」，再点 Gboard 的撤销箭头，网页恢复为「会议资料」。返回电脑页再打开同一网页，标题输入框仍是「会议资料」。页面事件与屏幕读回一致。测试后恢复原英文键盘，十二份摘录与原有历史逐项一致。本机记录在 `artifacts/ime-024/verification.json`。实体手机和 Linux 桌面输入仍各自待验。

`tool/check` 通过 15 项 Python、41 项核心与网关、299 项应用与平台测试。2 项可选截图跳过，129 个 Dart 文件格式一致，静态分析通过。设备上安装的 x86_64 APK 摘要为 `39569537f36c911c40798d751f72e7a23139067d280fa41069fb9335bc48eb3f`。`tool/build-apk` 生成的 ARM64 调试包摘要为 `bc366c77b07d9313305225e5eecc4917ba6ab84684aacd473a5f9d8d1e5dd0ff`，包内版本码为 2033，最低 Android API 为 29。

## 0.0.23+2032 · 按网页标题找到旧任务

0.0.22 的任务记录里有四条标题都显示为「容器协作：打开 http://127.0.0.1:37」。升级后，对话任务卡和任务列表显示最后保存的网页标题，列表下方保留原任务名。打开操作记录可以看到每一次保存对应的标题。标题来自与文件路径和摘要吻合的成功回执，读取列表时无需打开文件。

在飞行模式下，普通 x86_64 APK 从 0.0.22 覆盖升级到 0.0.23。在 Android API 37 模拟器上，从两段旧对话的任务分别打开「会议资料」和「PerAnt native fixture」。前者读回先前修改的 332 字节并提示差异，后者读回与保存回执一致的 261 字节。升级前后，12 份文件、任务、消息和操作记录逐项相同。x86_64 安装包的 SHA-256 为 `06e4f435a01044f1d5a50f76f635ce5991dd346751d7e0b97f8f2560b252c60a`。本机记录在 `artifacts/task-titles-023/verification.json`。

`tool/check` 通过 15 项 Python、41 项核心与网关、298 项 Flutter 应用与平台测试，另有 2 项可选截图跳过。129 个 Dart 文件格式一致，静态分析通过。ARM64 调试包的 SHA-256 为 `0ce40388952f10edeaa0d7b71a9eb710d458c16b28da07f1e3724f525c2aafd5`。原生 ARM64 Android 手机上的 Linux 桌面交回仍待实测。

### 浏览器收起后的内存与请求

在这份 x86_64 调试包上做了两轮对照。API 37 模拟器配置 3 GiB 内存，使用 WebView 145.0.7632.218，保持亮屏与飞行模式。用 `adb reverse` 打开本机固定页面，页面每秒向同一服务器发一次空响应 GET，带递增序号和 `document.visibilityState`。先按 Android 返回键收起网页，再打开同一页并按 Home 切到后台，最后在应用里确认关闭浏览器。

| 第二轮状态 | 观察时间 | 服务器收到的定时请求 | PerAnt 主进程 PSS | 网页渲染进程 PSS |
| --- | ---: | ---: | ---: | ---: |
| 首次打开网页前 | 24 秒 | 0 | 432.9 MiB | 无绑定 |
| 可见 | 30 秒 | 30 | 506.1 MiB | 64.1 MiB |
| 收起，留在电脑页 | 7 分钟 | 首分钟 57，随后六分钟 0 | 505.2 MiB | 65.8 MiB |
| 从可见网页按 Home | 60 秒 | 58 | 506.2 MiB | 65.7 MiB |
| 明确关闭网页 | 30 秒 | 0 | 535.7 MiB | 无绑定 |

两轮在可见、收起及后台首分钟的相同观察窗内得到相同计数。重新查看和返回前台后，均在 24 秒内收到 24 次请求，每轮主文档只加载一次。内存取 `dumpsys meminfo` 的 PSS 中位数，按共享页比例分摊。第二轮用 Android 服务绑定确认渲染进程属于 PerAnt。关闭后渲染器绑定消失，主进程仍高于冷启动基线。请求数仅统计这个页面的定时 GET。4 GB 实体手机的资源与耗电仍待实测。本机原始记录在 `artifacts/browser-idle-023/run-1/verification.json` 和 `run-2/verification.json`。

## 0.0.22+2031 · 从原任务打开网页摘录

小蚁成功保存网页后，原任务的保存记录上会出现「打开网页摘录」。编辑器按那一次保存的路径读取磁盘，并与当时的 SHA-256 比较。早期只有工具回执的历史记录也支持这个入口。中断操作仍可通过「核对工作文件」确认写入结果。

在 API 37 x86_64 模拟器上，保留 0.0.21 的任务与 12 份实际摘录，将应用升级到 0.0.22 并启用飞行模式。以下两条路径使用普通产品 APK，SHA-256 为 `a0f4ba526b812d4e18ad65c191fe16da6f5ca529c3a616a3d5670813b1e80bed`。

| 入口 | 实际结果 |
| --- | --- |
| 会议资料的对话任务卡 | 打开 308 字节的原文，标题、来源与“会议决定在周五复核资料，负责人是林青。”都与磁盘一致。手动追加八个汉字后为 332 字节。 |
| 重启后的「任务与操作记录」 | 重开会议资料时可见修改后的整份正文及差异提示。选另一段对话的保存记录，则打开其 261 字节的表单摘录，摘要与原回执相同。 |

临时移走第二份测试摘录时，历史入口提示“工作区文件或文件夹不存在”。恢复原件后从同一入口重试成功。最终仍有 12 份文件，其中 11 份的摘要与升级前相同。任务、操作、消息和最近一次手动保存记录也逐项一致。

归档的 ARM64 调试包 SHA-256 为 `eec53295e9d8ffe7156698cea1717d7824946d03c16ca7145620be343718a5ff`。在同一模拟器通过 Android 的 ARM64 转译冷启动这个包，从原任务读回了修改后的 332 字节。两个 ABI 的已安装 APK 摘要都与各自的构建产物一致。原生 ARM64 手机上的同一 Linux 桌面开档与交回仍待实测。

## 0.0.21+2030 · 浏览器文字输入与点击

网页截图回执现在会说明顶层页面是否有可编辑的焦点。填写草稿时，小蚁可以先按 Tab 移动焦点，再输入并查看屏幕上的结果。模型保存网页并结束回复后，任务卡会分别显示保存份数和文字发送次数。文件内容、输入框里的字和任务回执可独立核对。

测试沿用 0.0.20 的 API 37 x86_64 模拟器配置、Qwen3-VL-8B-Instruct 本机服务和原题。首个候选包中，焦点回执正确指出输入框未聚焦，但模型反复点了按钮，达到十二轮上限，生成文件为零。第二个候选包把焦点提示放到截图旁，按设备实际能力提供协作说明。三个新对话均完成了中文表单，耗时 19.9、18.6 和 18.5 秒。

同一候选包的长页回归失败。页底链接约在第 1116 像素行，模型反复点击第 937 行。这个位置与模型按整幅图高度给出的相对坐标相符。最终候选将隐藏浏览器从 1000×1200 调为 1000×1000，保留截图像素作为点击单位。打开浏览器界面时仍采用手机实际视口。[阿里云视觉定位坐标说明](https://www.alibabacloud.com/help/en/model-studio/vision)

最终 x86_64 产品包 SHA-256 为 `583418ba7e71cc713b3fb9bd7cb440a159c59f3c34c694697a3d41ce2e41c1e7`。以下五轮分别新建对话，由模型自行选择工具。每轮结束后，独立从应用目录读取新增文件，对照返回路径、字节数和 SHA-256。

| 场景 | 同包实测 | 耗时 |
| --- | --- | --- |
| 中文表单 | 3/3。每轮按 Tab 后获得可编辑焦点，发送一次完整草稿。页面输入事件和保存前的模型截图均有整句。每轮仅生成一份 261 字节的摘录，含公开正文和来源，排除了草稿。 | 18.5、18.2、18.4 秒 |
| 长页 | 1/1。滚动后一次点击进入 IANA，模型看见 Example Domains，答复路径指向该落地页的 1553 字节摘录。 | 25.5 秒 |
| 延迟正文 | 1/1。模型请求等待 5 秒，保存前看到了周五复核的决定和负责人林青，随后生成 308 字节的摘录。 | 10.7 秒 |

在同一产品包上手动打开表单、输入并保存，也只新增一份 261 字节的摘录。独立的设备集成包跑过七项真实 WebView 用例，覆盖从输入框切换到按钮时的焦点状态、旧截图失效、取消长按和页面错误。Android 插件的 73 项 JVM 测试通过。

本地 ARM64 调试 APK 的版本为 `0.0.21+2030`，SHA-256 为 `8f092622443f1e73f42fadf0e535489a6a9f8c089e5c2dcde4bf0e7ce38eae0d`。原生 ARM64 手机上的桌面开档、中文修改和交回仍待实测。

## 0.0.20+2029 · 真实模型网页验收

在 Android API 37 x86_64 上，0.0.19 的手动浏览器能打开网页，模型协作却在检查 ARM64 Linux 时结束。SQLite 中该任务没有任何工具操作，本机模型服务收到零请求。0.0.20 依据原生桥报告的工作文件能力提供浏览器和文件工具，设备不支持的桌面或命令也不能通过模型自行提议来调用。

测试使用独立 Android 模拟器、产品入口、逐任务授权和 Chat Completions。本机 RTX 5090 Laptop 运行 Qwen3-VL-8B-Instruct，采用 Q4_K_M 权重及 F16 视觉投影。每次新建对话，记录模型收到的截图、任务操作和磁盘文件的 SHA-256。两个中文页面通过回环测试服务提供。模型自行选择每步工具及保存时机。[固定模型版本](https://huggingface.co/Qwen/Qwen3-VL-8B-Instruct-GGUF/tree/f982a07559d4a2f6c8744d840bf6fccab30eea96) · [llama.cpp b12816](https://github.com/ggml-org/llama.cpp/releases/tag/b12816)

首个 x86_64 候选包的 SHA-256 为 `29a1b1adb143bf9edb3e0a56157548e5048affef0dfdf576af54915086486d5a`。三个场景各运行一次。长页滚动并进入 IANA 后生成一份正确文件，额外点击使用了已经失效的画面，任务显示失败。延迟正文生成一份正确文件，但模型作出保存决定时看到的仍是占位文字。中文表单点击了按钮，输入框没有获得焦点，达到十二轮上限，新增文件为零。

第二个候选包（SHA-256 前缀 `46635c78971a`）改进了保存条件和输入焦点的提示。长页任务 13.6 秒完成，新增一份正确文件。延迟页在 5.9 秒时收到模型“会等待”的最终答复，本轮随即结束，文件为零。表单在 28.8 秒达到轮次上限，文件为零。三个场景各运行一次，手动对照在这一安装包上各保存一份正确摘录。

最终 x86_64 产品包 SHA-256 为 `3dd3a69bcce8e03aa31b39770617dac8e21fefd5947a57b9ede48dc207daba0d`。`browser_capture` 新增可选的 0 至 5 秒等待，取消会提前结束。以下三次使用相同模型、参数和安装包，每个场景一次，耗时从设备创建任务计至结束。

| 场景 | 模型实际操作 | 新增文件 | 耗时 | 验收 |
| --- | --- | ---: | ---: | --- |
| 长页 | 打开 example.com，截图、滚动并点击页底链接。回执路径和磁盘摘录都指向 IANA 的 Example Domains。 | 1 | 19.2 秒 | 通过 |
| 延迟正文 | 模型自行要求截图前等 5 秒。保存前的截图和磁盘文件都含“周五复核资料，负责人是林青”，答复给出实际路径。 | 1 | 12.2 秒 | 通过 |
| 中文表单 | 模型点到按钮，完整草稿没有进入输入框。它保存了公开正文并给出路径，应用记录了先前失败的输入动作。 | 1 | 25.6 秒 | 未通过 |

把推理服务的图像编码下限调到 1024 后，以同一安装包和任务重试表单一次。15.8 秒后得到一份摘录，页面仍没有报告完整草稿输入。此轮应用显示已完成，实际操作记录只有点击和保存。验收须同时检查输入事件、保存前截图和磁盘文件。

在最终安装包的手动入口，复用已打开的 IANA 落地页保存，延迟页在正文出现后保存，表单在完整草稿可见后保存。三项各新增一份文件。表单文件 261 字节，含来源和“公开会议资料”，排除了草稿。两处手动表单对照都收到了页面的 `form_draft_matched` 事件。最终 ARM64 调试产品包 SHA-256 为 `4999ecb289ddab813ad354f17bc447b7badcc2bd98965d7389dccbf06334b623`，原生 ARM64 手机上的网页与桌面交接另行验收。

全仓检查通过。15 项 Python 测试、40 项 Dart 核心与 Gateway 测试、296 项 Flutter 与平台测试通过，2 项显式启用的测试跳过。128 个 Dart 文件格式一致，静态分析通过。

## 历史版本

**0.0.19+2028 · 找回中断保存的网页。** 从「电脑 → 工作文件」可以核对上次手动保存的摘录。小蚁保存的网页按原任务和操作单独核对。Android 先签发文件编号，本机记住目标路径和预期正文摘要，再将 Markdown 发布到共享工作区。手动核对入口只保存最近一次的路径和摘要。

在 Android API 37 x86_64 模拟器上，用真实 WebView 和 SQLite 保存中文网页，在文件写好、回执尚未交回应用时终止进程。重开后从工作文件读到相同内容，手动修改原件后看到了差异。两次核对指向同一路径，工作区只有一份摘录，核对期间模型请求为零。宿主测试另覆盖模型回执入库失败后从原任务核对，以及用户接管发生在保存记录入库期间的情况。

从相同源码构建的 x86_64 产品界面保存了 356 字节的中文摘录。断开样例网页并重启后，已核对标题、来源和正文，表单草稿未进入文件。手动修改后，归档的 ARM64 APK 在同一台模拟器上读回同一路径的 373 字节并显示差异。该 ARM64 APK 在此模拟器打开 WebView 时，Chromium GPU 线程在系统转译库 `libndk_translation.so` 中崩溃。原生 ARM64 Android 设备上的完整流程仍待验证。

**0.0.18+2027 · 中断后核对工作文件。** 模型写入文本前，操作记录先保存目标路径和预期 UTF-8 内容的 SHA-256。重开后从「任务与操作记录」可查看指定任务，在本机核对并打开原件。内容匹配时只更新对应步骤，保留整个任务的中断原因和原始操作回执。文件不同或缺失时仍可再查。旧版缺少预期摘要的操作保留原日志。

在 Android API 37 x86_64 模拟器（双核、可见内存约 3.82 GiB）上连续完成两轮强制退出与冷启动。每轮用固定工具参数写入含中文和表情的文件，在 SQLite 只存有执行中记录时结束进程。重开后通过任务菜单读到手动改过的正文，核对差异后仍保留待查步骤。恢复预期字节再打开，对应步骤已核对，任务仍为已中断。两轮核对的模型请求数均为 0。宿主回归另覆盖回执丢失、文件缺失、存储失败后的重试及旧版记录。

**0.0.17+2026 · 从桌面交回小蚁。** 手动编辑后，可在同一桌面确认剩余步骤和模型服务。新任务的第一条请求携带交回后的画面，普通聊天草稿保留。宿主回归覆盖三个产品入口、Chat Completions 与 Responses 两种协议，以及截图期间接管或更换桌面的情形。

用 Flutter 界面连接断网的双核 ARM64 Linux 与真实 Writer 时，复现了按键已送达、截图仍显示旧文字的问题。交回后沿用桌面输入的 900 毫秒重绘等待，首张 720 × 540 截图已能读到「用户核对标题。」。固定模型响应依据新观察续写「小蚁续写摘要。」并保存。重开 ODT 副本后两处文字各出现一次，原模板摘要一致。真实视觉模型与 Android ARM64 实体机上的办公流程仍待验收。

**0.0.16+2025 · 共享桌面的中文输入与接管。** 输入法选词后才能发送。连点发送只提交一次，下一句草稿会保留。Xfce 随附的 GTK 应用使用 Unicode 组字输入，解决了 Writer 在连续输入新汉字时偶尔串字的问题。Mousepad 和终端已分别写入并读回相同的中文、扩展汉字和表情。

在断网、限两个 CPU 的 ARM64 Linux 用户态模拟器中，真实 Writer 完成六轮另存、接管、交回、保存并重开。三轮使用日常短句，另三轮的两段文字各含 96 个不同汉字，并分别加入「𠮷」和「😀」。逐字检查六份 ODT 正文，两段各出现一次、顺序正确，模板摘要一致。六次旧截图动作均被拒绝，交回后取得新截图耗时 69～133 毫秒。从输入测试返回到验证保存并重开，短句耗时 7.12～7.43 秒，长文本耗时 64.06～68.33 秒。续写由固定测试指令驱动，真实视觉模型、实体 Android 输入法和 4 GB 真机仍待验收。[Writer 设备用例](../apps/perant/integration_test/desktop_office_test.dart)

宿主检查通过 326 项 Dart/Flutter 测试和 15 项 Python 测试，另有两项可选截图跳过。Android 平台插件离线 Gradle 检查通过，72 项 JVM 测试结果无失败。ARM64 调试包已核对版本号、ABI 及内置桌面脚本摘要。归档时重新生成 Gradle 的临时 APK，清除了这次增量打包留下的 42.3 MiB 空隙。最终包为 572,141,322 字节，包内 860 个文件逐一比对摘要相同，签名证书一致，APK v2 签名及 16 KiB 对齐检查通过。

**0.0.15+2024 · 从网页摘录直接进入编辑。** 从聊天或电脑页的浏览器保存网页文字，点「打开工作文件」即可编辑对应的 Markdown。打开时读取磁盘上的当前版本，工作区被占用时可从同一回执重试。手动保存会核对当前网址，模型保存仍须匹配最近一次截图的页面修订。

Android API 37 x86_64 模拟器使用 WebView 145.0.7632.218，系统报告 2 个逻辑核心和约 3.82 GiB 可见内存。7 个浏览器业务用例全部通过。在未安装 Linux 的工作区中，中文表单流程连续 30 轮核对草稿排除、唯一文件、编辑器读回、中文修改、过期写回拒绝和从文件列表重开。每轮完整流程耗时中位数 5.324 秒，P95 为 5.468 秒，最长 6.826 秒。宿主检查通过 325 项 Dart/Flutter 和 15 项 Python，另有两项可选截图跳过。真实模型对照与原生 ARM64 Android 上的 Xfce 同机流程仍待验收。[设备用例](../apps/perant/integration_test/computer_browser_test.dart)

**0.0.14+2023 · Linux 触屏桌面。** 深色 Xfce 面板和窗口共用一套配色，窄屏优先给任务列表留出位置。已验证三种尺寸下的桌面与 Thunar。相同 ARM64 模拟环境中，20 次窗口切换的中位耗时从 134.8 毫秒变为 133.1 毫秒。截图、计时口径与真机验收边界见[桌面应用记录](DESKTOP_APPLICATIONS.md)。

**0.0.13+2022 · Linux 桌面验收版。** 浏览器保存网页后可返回原 Xfce 桌面，由 Thunar 定位到回执的具体文件。Linux 端只接收当前会话中生成的摘录路径；切换控制权或文件消失时会报告失败。点击定位不会重复创建摘录，用户在文件管理器里打开选中的文件即可编辑。

项目实际的 ARM64 Alpine 桌面组件在隔离的 Linux 环境中完成三轮摘录定位、打开、编辑和磁盘核对，Xvnc 始终为同一个进程。Writer、Calc 和 Impress 各完成一次原生文档编辑、保存和重开。宿主通过 323 项 Dart/Flutter、14 项 Python、72 项 Android JVM，另有两项可选截图跳过。环境差异、应用入口及待完成的手机验收见[桌面应用记录](DESKTOP_APPLICATIONS.md)。

**0.0.12+2021** 修复了本机会议纪要中无来源的决定、负责人和日期。0.0.11 的日常使用包在 4 GB Android 模拟器上收到单句 `PerAnt offline office roundtrip 011` 后，生成了原文中没有的“技术团队”和“2024-10-27”。新版本逐段请求模型选择原文编号，逐层汇总时继续从已有引文中选择。应用只根据原资料和所选编号写入正文，每条引文附资料修订对应的 Unicode 字位。连续长句需要截取时另有标记。编号不合法时按原文顺序保留摘录，并在草稿中说明。

本机两台 Android API 37 x86_64 模拟器都以 Qwen3.5-0.8B、2K 上下文跑完五份合计 20,000 字的重复主题样本。4 GiB 用时 730.545 秒，3 GiB 用时 735.300 秒。后者逐条核对草稿中 113 处引用，涵盖全部五份资料，文本与所列字位完全一致。另测单句、已决定与明确待定三种输入，原文均得到保留。该结果验证出处准确性，真实会议的重点取舍仍待人工验收。

内存记录更正：原测试 AVD 请求 3072 MiB，但模拟器把配置提升到 4096 MiB，Android 报告 MemTotal 4,007,044 KiB。0.0.8 的 249 毫秒和 0.0.10 的首次十轮恢复均按 4 GiB 记录。显式限制 QEMU 内存后，Android 报告 3,041,164 KiB；在该配置下复跑 0.0.10 的十轮进程中断（含五次熄屏/唤醒），恢复十份已确认资料，自动请求为零，每次启动均验证测试库满额后的事务回滚及重试。

日常 APK 覆盖安装时保留了旧版中断任务选择的两份资料。点击继续后从原文重新选句，只产生当前草稿且清除该任务的进度；随后用 0.0.11 的单句复现材料再次生成，重点及分段两处均逐字保留原句。宿主检查通过 320 项 Dart/Flutter 和 14 项 Python，另有两项可选截图跳过。

0.0.11 未完成的任务会保留资料选择、模型和上下文。首次继续时重新核对来源指纹并从原文选句。已保存为文档的历史草稿仍按原修订保存，用户可以回到原资料重新整理。

**0.0.11+2020** 支持从已完成的步骤继续本机会议纪要。在「文件 → 整理纪要」可以看到上次选中的资料、模型、上下文和已保存步数，也可确认清除进度。每个完整分段或汇总结果保存到本机 SQLite；最终草稿与清除进度一起提交。资料的内容或修订、模型权重、上下文和算法版本必须匹配。未完成的私有进度不进入备份。

4 GB Android API 37 x86_64 模拟器、Qwen3.5-0.8B、2K 上下文：两份中文资料共四段。两段已保存时从模拟器外终止应用进程，重开后实际复用两步，完成六步生成，数据库只出现一份 482 字的纪要草稿。宿主回归另覆盖在汇总阶段中断、修改来源、迟到写入、重复发布及手工清除。该次设备验证覆盖离线推理，不涉及真实云服务的断点续接。

同一场景在模拟器开启飞行模式并关闭 Wi-Fi、移动数据后再次通过。运行前后 Android 均报告没有默认网络。复测后还原了模拟器网络设置。

在归纳第二段时，用 Android Activity Manager 向当前进程发送 `RUNNING_CRITICAL` 低内存通知。应用停止当前归纳、释放真实推理引擎、保留已完成的第一步；用户再次点击加载后引擎就绪，SQLite 中的进度相同。该测试验证系统通知的处理，实际内存耗尽和厂商后台策略仍需真机验证。

复测使用专用 AVD 和已校验的 0.8B 模型。安装由 `integration_test/meeting_recovery_test.dart` 和 `--dart-define=PERANT_KILL_MEETING=true` 构建的 APK，运行 `tool/android-model-recovery.ps1 -Target <模拟器序列号> -Probe Meeting`。低内存用例改用 `integration_test/local_model_pressure_test.dart`、`--dart-define=PERANT_EXTERNAL_MEMORY=true` 和 `-Probe Memory`。

**0.0.10+2019** 在首次初始化 Linux、安装中文推理模型与嵌入模型前显示存储估算。Android 从应用私有目录所在分区读取当前可用字节。GGUF 续传会扣除已下载部分，空间不足时在发起 HTTP 前报告缺口，保留断点。

4 GiB Android API 37 x86_64 模拟器完成十轮后台、终止 PerAnt 测试进程并从冷启动恢复，其中五轮包含系统熄屏、唤醒和解锁。每轮在已经确认的中文文档保存完成、固定回环请求开始后终止进程；重开后十份文档逐字一致，十个任务均显示中断，旧授权不可复用，自动发起请求数为零。每次启动还对独立 SQLite 数据库设置页数上限，实际触发 SQLITE_FULL，检查失败编辑没有产生新修订或新检索结果，解除上限后成功保存。该方法限定测试库，不占满设备分区。系统自行回收、物理断电和实体机厂商策略仍待验证。

复现时在专用 Android 模拟器安装由 `integration_test/storage_pressure_test.dart` 和 `--dart-define=PERANT_PROCESS_PROBE=true` 构建的调试包，运行 `tool/android-recovery-stress.ps1 -Target <模拟器序列号>`。脚本只在测试进程发出就绪信号后终止该应用。

**0.0.9+2018** 的模型设置可在首次保存前向指定服务获取模型列表，也支持手填 ID。已保存的配置可分别编辑、切换和删除 Key。保存或切换本身无需网络，切换后重新建立协议上下文。服务、模型、采样参数或凭据变化后重置验证状态。基础测试发送固定短文本，工具测试以两轮固定消息检查 echo 参数、调用身份及最终 PONG 回复。两个协议均支持选填 temperature 和 top_p。

Android API 37 x86_64 的回环测试覆盖目录去重、两个独立凭据、关闭并重开 SQLite 后切换配置、双协议工具回合、错误参数中止及备份排除凭据。测试在独立数据库运行。宿主静态分析通过，314 项 Dart/Flutter、14 项 Python 通过，另有两项可选截图跳过。该回合验证本地实现；真实供应商记录仍以 0.0.1 的 DeepSeek 实测为准。

**0.0.8+2017** 为 SQLite 增加按需读取的资料目录。列表保留修订身份，打开编辑器、版本差异或记忆出处时加载所选正文。引用预览和发送前核对只读取指定修订中的局部片段。备份显式遍历全部修订，未浏览的正文随导出读取，不加入界面缓存。旧快照仍可打开；首次缺少提取记录时逐份检查已确认资料的偏好语句。数据库代数发生变化时，过期实例拒绝读取旧引用和覆盖新数据。

4 GiB Android API 37 x86_64 模拟器用 1,000 份资料和 1,001 个修订冷启动，249 毫秒完成初始化。启动、查询和引用核对累计载入完整正文 0 份，打开当前文档及旧版本后为 2 份，编辑并导出全库备份后为 3 份。另一组 500 万字、18,500 个片段的 FTS4 测试中，50 个关键词全部命中前五，查询 P50/P90 为 2.447/12.033 毫秒。六个设备用例还覆盖了旧大快照迁移、30 个修订、PDF 分页、记忆编辑与删除、重开和回环服务的引用问答。宿主回归通过 312 项 Dart/Flutter、14 项 Python，另有 2 项可选截图跳过。

**0.0.7+2016** 把 Qwen3.5 文本推理接到设备 CPU。两款 Q4_K_M 文件可下载或从系统文件选择器导入，校验字节数和 SHA-256 后发布到应用私有目录。下载中断时保留断点，服务器忽略 Range 时重新接收并校验。模型文件单独安装。Android 应用选用 llamadart 0.20.2 的 llama.cpp 原生发行 v1.0.0-3，Apple 工程声明同版 SwiftPM 插件。两种模型分别占 532,517,120 和 1,280,835,840 字节。源模型为 Apache-2.0，量化文件分别固定在 [0.8B 修订](https://huggingface.co/unsloth/Qwen3.5-0.8B-GGUF/tree/6ab461498e2023f6e3c1baea90a8f0fe38ab64d0) 和 [2B 修订](https://huggingface.co/unsloth/Qwen3.5-2B-GGUF/tree/f6d5376be1edb4d416d56da11e5397a961aca8ae)。[推理适配器](https://pub.dev/packages/llamadart/versions/0.20.2) · [原生构建来源](https://github.com/leehack/llamadart-native/releases/tag/v1.0.0-3)

「本地中文模型」支持直接提问、查已有文档和创建新笔记。模型只决定建议的操作类别，查找词或笔记文字取自用户指定的「原文」，执行前会显示供确认。支持 Linux 的设备还可选择用既有固定 Python 程序整理笔记。编辑器可对选中的 1–320 字生成润色建议，显示逐字差异，接受后进入编辑草稿。已确认修订可以另存为 UTF-8 Markdown。会议纪要支持 1–5 份资料，合计最多 20,000 个 Unicode 码点，按最多 480 字一段归纳，再分层汇总，各段附资料版本和字位。取消、写入冲突和输出达到上限会中止发布。

Android API 37 x86_64 模拟器配置 4 GB，CPU 推理使用 2 个线程。每组包含 20 条查资料、20 条建笔记与 10 条超出范围的指令。正确项计入精确参数和合理拒绝，其中 10 条显式超范围指令由应用先行识别。P50/P90 为从提交到建议或澄清的用时，样本含拒绝，正式动作仍需用户确认。两款模型均实际生成了含「北京」的中文回答。观测窗内应用进程的最大采样 PSS 分别为 1,014,715 和 1,665,257 KiB。

| 模型 | 上下文 | 正确 | 加载 / 加载后首条 | 已加载 P50 / P90 |
| --- | ---: | ---: | ---: | ---: |
| 0.8B | 2K | 49/50 | 1.448 / 3.094 秒 | 2.773 / 2.817 秒 |
| 0.8B | 4K | 49/50 | 0.367 / 2.842 秒 | 2.796 / 2.877 秒 |
| 2B | 2K | 50/50 | 2.198 / 7.190 秒 | 7.158 / 7.669 秒 |
| 2B | 4K | 50/50 | 0.372 / 7.321 秒 | 7.231 / 7.417 秒 |

各配置之间卸载原生引擎，操作系统文件缓存可能仍有效。调整前同一题集为 43/50 和 38/50，调整后的成绩适用于这组回归题。默认使用 0.8B、2K。2B 未达到约 5 秒目标，实体机成绩待测。

同一 4 GB 模拟器以 0.8B 处理五份共 20,000 字的合成会议资料，45 个来源片段、四轮汇总用时 727.907 秒，生成 3,520 字草稿。测试核对五份资料的身份与版本、五组字位、预算和期限，随后实际润色选中文字并取消另一次流式生成。每份样本重复一个主题，真实会议的归纳质量仍需独立评审。宿主通过 312 项 Dart/Flutter 和 14 项 Python，另有两项可选截图跳过。

**0.0.6+2015** 提供可暂停、可继续的设备端语义索引。原文更新或删除会退役对应向量，重复片段共享向量。模型与词表按固定 SHA-256 校验，支持网络下载和本机文件导入。「引用本机资料提问」仅发送本轮问题、所选片段标题、引用编号与正文，本地任务记录保存来源修订和位置。后续普通消息不会复用这次引用问答的请求或回复。双协议的请求边界经测试端点验证。

Android API 37 x86_64 上，BGE INT8 的 50 道同义改写题 Top-5 为 49/50，5 道无答案题均未返回资料。千份语料包含重复文档，共 500 万字符、18,575 个片段，去重后 92 个向量；建向量用时 19.202 秒，查询 P50/P90 为 376/388 毫秒。该结果不能外推到 18,575 份互异片段或低配真机。宿主 CPU 另用同一组 50 道改写题对比：原精度、INT8 的 Top-1 分别为 40、41，Top-5 均为 49。设备实验采用公开转换的固定版本与原配词表，ONNX Runtime 由 flutter_onnxruntime 1.9.0 提供。[原始模型](https://huggingface.co/BAAI/bge-small-zh-v1.5) · [固定 ONNX 版本](https://huggingface.co/Xenova/bge-small-zh-v1.5/tree/75c43b069aac4d136ba6bc1122f995fedcfd2781) · [移动端插件](https://pub.dev/packages/flutter_onnxruntime/versions/1.9.0)

**0.0.5+2014** 在「文件」中搜索资料名称和正文，点击片段会打开当前修订并选中关键词。本地长期记忆保存来源与修订，允许修改、删除及暂停自动提取。工作区备份同时保存记忆和删除抑制记录。Android API 37 x86_64 的 SQLite FTS4 压测采用 1,000 份、500 万字符的合成语料。数据库 44,183,552 字节，首次保存及建索引 3.206 秒，重开并载入工作区 240 毫秒。50 个标注关键词均在前五条中命中。查询调用耗时 P50 为 2.679 毫秒，P90 为 4.061 毫秒，最长 6.664 毫秒。该计时不含界面绘制，语义改写另行验收。

**0.0.4+2013** 从已确认的资料生成独立课件大纲。用户编辑和确认大纲后，可将它导出为含原生文本框的 PPTX。「PerAnt 入门」五页样本已用 Microsoft PowerPoint 16.0 验证可编辑、可另存和重开。相同资料可以导出静态 HTML，Android 工作文件编辑器可预览和修改生成的页面。导出文件无需连接模型服务。

**0.0.3+2012（2026-11-20）** 已能从文件页导入 Word 和文字 PDF，从最多五份资料生成带行号和版本引用的本机会议草稿。编辑器可比较历史，恢复后另存新修订，确认后导出。工作区备份保留正文与历史、对话、任务与偏好，恢复前确认整体替换，诊断文件按字段清单输出计数及最近状态。Android API 37 x86_64 实测了中文 PDF 按页提取、超过 2 MB 的旧 SQLite 快照迁移、连续 30 个修订写入、重开及删除。独立 PDF 阅读库验证了 6 页 A4 的中文长段、跨页表格与文字边界。Android 系统文件选择器已实测导入 DOCX 和文字 PDF，确认后另存两种格式，取回文件后均能读回最后一段。Microsoft Word 16.0 打开了 8 页 DOCX，修改 74 行表格中的单元格后另存并重开成功。iOS 端尚待编译与设备验收。

PDF 使用随应用分发的霞鹜文楷 1.530。原版 TTF 的 SHA-256 为 `2d73eea94ad808999d90c0000c239a84a33b09d4bc6ab6c5b8bbf1eda8a7fc8b`，OFL 许可随字体打包。Android 的 PDF 文字提取采用 PdfBox-Android 2.0.27.0。[字体来源](https://github.com/lxgw/LxgwWenKai/releases/tag/v1.530) · [PdfBox-Android](https://github.com/TomRoush/PdfBox-Android)

**0.0.2+2011 历史记录。** Android 工作文件与网页保存可在首次安装 Linux 前使用。Android API 37 x86_64 模拟器上的 10 个业务用例中通过 9 个：WebView 与工作区 7 个、原生安全存储 1 个、SQLite 文档编辑与重开 1 个。文件流程的单个用例连续运行了 30 轮。离线 Python 文档用例在架构检查处失败，设备明确提示需要原生 ARM64。宿主 Python 14 项、Dart 与 Flutter 共 293 项、Android JVM 72 项通过，另外 2 项可选截图用例跳过。复测方法与 Writer 验收条件见[开发计划](../TASK_PLAN.md#第一轮的交付与验收)。

**0.0.1+2010（2026-11-16）历史记录。** 版本号自本版起从 0.0.1 重新计算，构建号继续递增；下文的 0.6～0.9 均为旧编号。本版第一次用真实 DeepSeek API 在 4 GB 模拟器上实测，修复了普通聊天假装执行、电脑入口不可达、截图坐标偏差、滚动后截图空白、网页首次保存失败等问题。普通聊天、模型写文件、模型操作桌面终端、模型打开网页点击链接并保存（最终构建连续 5 次）、手动浏览保存、本地整理和终端通过。Python 14、Dart 292、Android JVM 72 通过。逐项记录与未验证范围见 [0.0.1 说明](releases/0.0.1.md)。

**以下为旧编号 0.9 的记录。** 0.9.0+2009 为 Concept 06 移动端界面与图标迁移。三导航、圆框小蚁、真实授权与本机偏好已接入。本地 Dart 280 / Python 14、格式/静态分析通过；4 GB / 宿主 GPU 的 API 36 ARM64 原生 smoke 3/3 通过。最终 APK 的三尺寸布局、键盘返回和系统图标已核对，3 GB 软件渲染冷安装超时保留为失败。范围见 [迁移与验收说明](UI_CONCEPT06_IMPLEMENTATION.md)。

**以下为 0.8 的历史基线，独立计数，不作为 0.9 新增通过项。** 0.8.0+2008 实现网页正文保存到共享工作区。其 `tool/check`、Android JVM 72/72、共享 C 发布核心 probe 6/6、Android 集成 19/19 及 0.8 APK 静态/安装一致性均已通过；人工保存→桌面打开流程未完成。历史 0.7 的 28 项设备结果不累加为 0.8 通过数。M0 双端与完整 M1-D 关卡仍未完成。

文中标注的本地开发证据和构建产物（如 `artifacts/`、`.tooling/` 与生成的运行资源）未随本次源码发布；源码预览的验证范围以文内记录为准。

## 历史 0.8 的实现

| 部分 | 当前内容 | 验证边界 |
| --- | --- | --- |
| 工作区与许可 | Flutter 共享应用、三个包、SDK 包装器、GPL-3.0-only | 本地开发，远端发布结果另记 |
| 对话与模型配置 | nanoMuse 参考、多会话、可跳过 API、预设与凭据引用；两种 OpenAI 格式协议 | 未用真实用户 Key 验证所有供应商 |
| Linux / Python | PRoot/匹配 loader、Alpine 3.24.4、Python 3.14.10、JNI PTY、独立 `/workspace` | Android ARM64；iOS、实体低配手机和其他 ROM 待测 |
| Linux 桌面与办公 | Xvnc/Xfce、Thunar、终端、Mousepad、设置；LibreOffice Writer/Calc/Impress、zh_CN、GTK3、私有办公配置 | 历史 0.7 v6 桌面 3/3、Writer ODT/DOCX 2/2；本轮未重跑，Calc/Impress 和复杂格式未验 |
| 原生浏览器 | 同一电脑工作区内的 Android WebView；地址、历史导航、网页交互与接管；电脑应用面板/聊天更多入口 | 用户明确选择原生浏览器路线；Linux Firefox 原型失败并已移除；历史 0.7 原生设备 5/5；本轮 0.8 浏览器回归 5/5 |
| 按需显示 | 桌面前台连续 RFB、隐藏释放帧和图像；浏览器按需捕获 PNG、临时挂载与 Bitmap 释放 | 保留 X server/窗口和 WebView 会话仍占内存；隐藏不保证 JS timers 或网络停止 |
| 模型协作 | 文件、Shell、desktop 工具及 browser_open/capture/action/save_page；最新观察/revision、控制权与取消检查；截图副本叠加像素标尺，输入回执附带新截图 | 协议测试使用 fixture PNG / MockClient；0.0.1 用 DeepSeek `deepseek-chat` 在模拟器上实测了桌面终端与一个网页任务，其他供应商未测 |
| 网页正文资料 | 用户“保存网页文字”、模型 `browser_save_page`；固定 DOM 提取、来源/时间、明确截断、256 KiB Markdown、根目录新建 | 本轮 Android 保存 4/4、最终 APK/安装一致性通过；最终人工保存→桌面打开流程未完成，不等于下载附件或上传 |
| 文件与产物预览 | `/workspace` UTF-8 编辑、SHA256 冲突、Markdown、独立静态 HTML WebView | 通用文件 API 与活跃 guest/桌面互斥；专用正文导入允许已就绪桌面；静态预览继续禁脚本、禁网络 |
| 数据与恢复 | SQLite 文档/任务/会话/操作，凭据存储；取消及重开不重放；PNG 不入库 | 不含向量索引、长期记忆、完整备份或跨进程恢复 |
| 本地文字整理 | 固定 Python、真实 Markdown 草稿、编辑和确认 | 保留原文并规范排版，不生成语义摘要 |

## 0.8.0 本轮状态

| 检查 | 当前结果 |
| --- | --- |
| 格式、静态分析、完整宿主测试 | **通过：Dart 252**（核心/网关 38、平台/应用 214）、**Python 14**，全格式与静态分析通过；另 2 项可选截图跳过 |
| 模型浏览器协议 | **17/17 通过**；含 Chat/Responses 保存回执持久化、单次观察、无云授权拒绝、取消/接管、未知结果屏障和回执保存失败后不重试；属于模拟 API/桥接测试 |
| Android JVM | **72/72 通过**，不代替真实 WebView、JNI 或应用端到端结果 |
| Android 原生共享发布核心 | **6/6 通过**；实际 API 36 ARM64 probe 使用生产 JNI 同一 `workspace_import.h`，测试独立临时目录，未访问应用数据；结果（`artifacts/android-browser-save-v08/native-workspace-import-probe.json`）与来源摘要（`artifacts/android-browser-save-v08/native-workspace-import-provenance.json`） |
| 本轮 Android 集成 | **19/19 通过**：网页保存 4、既有浏览器 5、容器 7、原生存储/文档 3；见汇总（`artifacts/android-browser-save-v08/integration-results.json`） |
| 最终 0.8 APK / 安装一致性 | **通过**：冻结包（`artifacts/apk/PerAnt-0.8.0-debug-arm64.apk`）、SHA-256（`artifacts/apk/PerAnt-0.8.0-debug-arm64.apk.sha256`）、静态核验（`artifacts/android-browser-save-v08/apk-verification.json`）与安装记录（`artifacts/android-browser-save-v08/installed-apk-verification.json`）；0.8.0/2008、ARM64、min29/target36、v2 |
| 最终 0.8 APK 人工入口 | **未完成**，状态 `incomplete`；人工记录（`artifacts/android-browser-save-v08/manual-apk-check.json`）及原始画面（`artifacts/android-browser-save-v08/manual-input-transfer-incomplete.png`）。未成功输入/提交目标网址，未取得保存回执或桌面编辑证据 |

本轮选择独立测试 AVD `emulator-5556`：API 36、ARM64、配置 3072 MiB / 2 核，实际 WebView `com.google.android.webview / 133.0.6943.137`，系统报告 MemTotal 3,047,188 KiB。原有 `emulator-5554` 的个人桌面与窗口保留；先前停止该会话的自动审批未通过，采用独立 AVD 继续验证。这个模拟器配置不是 4 GB 实体低配手机资源验收。

原生核心 probe 6 项与已通过的 Flutter 集成 19 项分别计数；本轮不重跑旧 Linux/Python 8、Writer 2 和桌面 3，不把历史通过数加成 0.8 设备总数。原生核心探针不证明完整应用链路，JVM 不证明实际 JNI 发布。最终记录集中在0.8 验收报告（`artifacts/android-browser-save-v08/VERIFICATION.md`）。

网页保存 4/4（`artifacts/android-browser-save-v08/page-save-results.json`）覆盖真实 DOM 排除、SPA 导航使旧 revision 失效、超限明确截断（最终 Markdown 262,142 字节）、已就绪桌面下发布并保留同 session/PID 6041 与可绘制 RFB，以及普通终端忙时拒绝导入。最终成功用例文件 343 字节，停止测试桌面后实际读回 SHA256 与独立 guest `sha256sum` 一致；这份读回证据与仅描述发布字节的正常工具回执分开。另浏览器 5/5（`artifacts/android-browser-save-v08/native-browser-results.json`）和容器/原生存储 10/10（`artifacts/android-browser-save-v08/runtime-regression-results.json`）均通过。

冻结 0.8 APK 为 **503,977,705 字节（480.63 MiB）**，SHA-256：`d2209156497c5e8f194719426c9e46987bf82649535098fef5dc305aced4a649`。375 项资源、211 项归属与源码匹配，包内新增 JNI 动态符号已核验，17 项生产来源摘要与已完成宿主检查匹配；通过 `--use-application-binary` 启动的设备安装字节摘要一致，未重建或热更新。

测试过程中保留失败及重试记录。只修改了测试 PTY 事件归属和轮询方式，未修改生产初始化、放宽断言、预热或延长原有 100 秒完成等待；最终冷路径通过。调度竞争仍只是推测，不写成已确认原因。见尝试记录（`artifacts/android-browser-save-v08/test-attempts.json`）及测试源码检查（`artifacts/android-browser-save-v08/fixture-source-checks.json`）。

最终包在 Android Studio 嵌入的测试模拟器中启动到对话主界面，“更多 → 浏览器”打开 `about:blank`，保存按钮存在且处于禁用状态。人工尝试中宿主键盘/粘贴未按预期填入地址，软键盘输入出现丢字和重音字符，一次 CUA 调用超时；冷启动后曾出现 System UI 无响应提示并选择 Wait。上述观察不证明具体根因，也不是成功导航或保存。没有实际保存回执和在 Linux 编辑器打开文件的人工证据，人工链路仍未完成；自动化 19/19 与包体/安装一致性保持各自通过范围。

新增功能契约见[网页文字保存](BROWSER_PAGE_SAVE.md)：文件回执描述发布字节，不是活跃 Linux 后续修改后的读回；不覆盖原件，不下载附件或上传，不停止原桌面，取消后已发布文件可能保留。

## 历史 0.7.0+2007 验收

以下结果只证明该版冻结 APK 和当时的 v6 资源，不代替新增网页保存或本轮回归。

| 检查 | 当前结果 |
| --- | --- |
| 格式、静态分析、完整宿主测试 | **通过：Dart 223 项**（核心/网关 38、平台/应用 185）、**Python 14 项**、格式与全仓静态分析；另 2 项可选截图跳过。浏览器服务/查看器定向 **21 项**通过；使用模拟桥接/API，不等于设备或真实供应商验收 |
| 新增浏览器模型协议 | 9 项通过：Chat/Responses PNG 多模态、错误页 PNG 与加载状态回执、工具回执与来源标签、普通聊天无授权、过期观察、取消/接管后迟到截图、回执保存期间撤权、URL 与图片预算拒绝 |
| Android JVM | **66/66 通过**；属于原生契约与组件测试，不证明 WebView 实际渲染或办公 GUI 可用 |
| v6 原生桌面基线 | **3/3 通过**：真实菜单/Thunar/终端/设置/编辑器和文件持久化、隐藏单帧观察、paused 双图像句柄同步释放/恢复与 unmount 清理。见证据（`artifacts/android-desktop-v07/desktop-results.json`）；生命周期由 binding 注入 |
| 原生浏览器 | **5/5 通过**，含真实 JS/输入/像素、真实平台视图触控及旧 revision 拒绝、隐藏同页观察/重挂载、长按取消、历史/尺寸/关闭、弹窗取消、HTML 与空正文 HTTP 404 错误保留和恢复；见证据（`artifacts/android-desktop-v07/native-browser-results.json`） |
| 既有 Android 回归 | **18/18 通过**：容器 7、Linux/Python 8、原生存储/文档 3，见本轮结果（`artifacts/android-desktop-v07/runtime-regression-results.json`）；Linux 9 条记录属于 8 个用例，不按记录数累加 |
| Android 自动化合计 | **28/28 通过**：浏览器 5 + Writer 2 + 桌面 3 + 容器 7 + Linux/Python 8 + 原生存储/文档 3；均为实际 Android，未请求真实模型 |
| Office 启动器兼容 | 仅重试 `NORMAL_RESTART=81`，最多总计 3 次；3 个生成脚本语法检查与 21 个独立 Shell 功能场景通过，保留参数、环境、profile 和 stdout/stderr，其他错误码不重试。见证据（`artifacts/android-desktop-v07/office-launcher-shell-check.json`）；由新增 2 个 Python unittest 方法覆盖并纳入 Python 14，不按 21 个场景再次累加 |
| LibreOffice Writer | **2/2 通过**：ODT、DOCX 从测试模板经 GUI Save As 创建新文件，原模板不变；停止桌面后核对 ZIP/XML，重开追加保存后哈希改变且原文保留。DOCX 两次真实点击“使用 Word 2007 格式”，不使用 Alt+U。见证据（`artifacts/android-desktop-v07/office-results.json`） |
| 运行资源 | v6 冻结 manifest：355 个官方签名桌面/办公 APK、375 项运行资源，合计 **432,783,532 字节**；375 项资源与 211 项许可/归属文件已按最终 APK 逐项核对源码 |
| 0.7.0 APK | 冻结 APK（`artifacts/apk/PerAnt-0.7.0-debug-arm64.apk`） / SHA-256（`artifacts/apk/PerAnt-0.7.0-debug-arm64.apk.sha256`） 已通过 ZIP/签名/manifest/资源/许可校验，0.7.0/2007、ARM64、min29/target36、v2；设备安装摘要与交付一致。见包体（`artifacts/android-desktop-v07/apk-verification.json`）和安装记录（`artifacts/android-desktop-v07/installed-apk-verification.json`） |
| 人工入口复核 | **通过**；同一冻结 APK 的聊天/电脑浏览器、正式 Writer 入口与浏览器返回原 Writer 均已实际观察。见人工记录（`artifacts/android-desktop-v07/manual-apk-check.json`），状态 `passed`；Mac 解锁阻塞已解除 |

人工复核使用原冻结 APK，没有源码修改或热更新。浏览器返回后自动重连同一 Writer；Xvnc 30411、Xfce 30415、Writer 31023 前后保持不变。入口与往返不等于再次执行保存测试，保存/重开以独立的两项 Writer 设备结果为准。

冻结资源 manifest SHA-256 为 `60ee1f699facf6eb71985de0ca4b082cddd622701a410ccc667bd843bb8c66e6`。manifest 大小为 **99,837 字节**；对应启动脚本 **30,319 字节**，SHA-256 为 `5a4e3867a63d8256ee380ae75ab71568d4c68fbf759d3e339a3d6241bb84e73d`。这是资源清单及脚本摘要，不是 APK 摘要；最终交付包大小、摘要与签名已由包体记录确认，设备安装字节摘要一致。

LibreOffice 启动器直接使用官方 `soffice.bin`、显式 `URE_BOOTSTRAP`、GTK3 与 `SAL_ENABLE_FILE_LOCKING=1`；私有配置位于 `/root/.perant-office`，文档在 `/workspace`。浏览器采用独立 Android WebView，不依赖 Linux Firefox 或桌面查看器；没有模型 JS/关闭工具，也不开放网页下载、文件选择上传或权限授予流程。应用与使用入口见[基础应用说明](DESKTOP_APPLICATIONS.md)。

`browser_open` 回执只表示已请求打开。观察携带实际 PNG、`loading`、`error` 与 `page_loaded`；错误页截图仍可成功返回，`page_loaded` 只表示观察时加载已结束且无已知错误，不等于任务或内容成功。HTTP 404（有正文及空正文）错误保留与恢复、隐藏 alert/confirm/prompt 取消、远程明文地址导航前拒绝已纳入本轮 5/5；公网网站与 TLS 服务兼容性未在 loopback 场景中验收。

浏览器需要前台 Activity 才能按需观察和操作；隐藏查看页时卸载 viewer、停止连续截图并释放 Bitmap，保留同一页面会话。`onPause` / 隐藏不保证 JavaScript timers、网页网络或 Chromium renderer 内存归零，显式关闭才销毁会话。桌面隐藏也不终止 Linux 应用。后台常驻与锁屏续跑未实现。

自动化原生浏览器 **5/5 通过**，见本轮浏览器证据（`artifacts/android-desktop-v07/native-browser-results.json`）。测试 provider 为 `com.google.android.webview / 145.0.7632.218`，使用本机 loopback 页面，未导航公网或请求真实模型；系统 IME、OS 后台调度与 4 GB 资源不在这次通过范围。

Writer 的 ODT / DOCX 真实 GUI 保存与重开 **2/2 通过**，模板保持不变，停止桌面后核对实际 ZIP/XML 与修改哈希，见办公证据（`artifacts/android-desktop-v07/office-results.json`）。v6 桌面最终基线 **3/3 通过**，见桌面证据（`artifacts/android-desktop-v07/desktop-results.json`）；生命周期由真实 Android 上的 Flutter binding 注入，不证明 OS 后台调度。Calc/Impress、复杂格式与系统中文输入法不在这两项 Writer 通过范围内。

历史 0.7 Android 自动化合计 **28/28 通过**：浏览器 5、Writer 2、桌面 3，加既有回归 18（`artifacts/android-desktop-v07/runtime-regression-results.json`）（容器 7、Linux/Python 8、原生存储/文档 3）。Linux 日志有 9 条检查记录，但对应 8 个测试用例，按 8 项计数；均在实际 Android 上执行，没有真实模型请求。最终 APK 已通过静态校验与安装一致性，人工入口与往返复核已通过。

历史 0.7 冻结交付：ARM64 调试 APK（`artifacts/apk/PerAnt-0.7.0-debug-arm64.apk`）、SHA-256 文件（`artifacts/apk/PerAnt-0.7.0-debug-arm64.apk.sha256`）；自动化总结果（`artifacts/android-desktop-v07/integration-results.json`）、包体校验（`artifacts/android-desktop-v07/apk-verification.json`）、安装一致性（`artifacts/android-desktop-v07/installed-apk-verification.json`）。版本 0.7.0/2007、仅 ARM64、min SDK 29 / target 36、v2 签名；375 项运行资源与 211 项许可/归属文件已逐项核对源码。最终 APK 通过 `--use-application-binary` 启动，设备安装字节摘要与冻结交付一致；人工入口与往返复核已通过。

最终冻结 APK 的人工入口与往返复核（`artifacts/android-desktop-v07/manual-apk-check.json`）已通过：聊天“更多”打开原生浏览器，实际显示 `https://example.org/` 正文；电脑“应用 → 文档”打开“未命名 1 — LibreOffice Writer”；“应用 → 浏览器”恢复同一 URL 和正文，页头返回后自动 RFB 重连到原 Writer。Xvnc/Xfce/Writer 进程保持不变，未修改源码或热更新。三张原始 1080×2400 PNG：聊天浏览器（`artifacts/android-desktop-v07/browser-apk-api37.png`）、Writer 入口（`artifacts/android-desktop-v07/writer-apk-api37.png`）、电脑浏览器（`artifacts/android-desktop-v07/browser-from-computer-apk-api37.png`）。返回 Writer 已实际观察但未另存截图；文档保存证据仍来自独立的两项设备测试。这次公网 HTTPS 人工观察与自动化 loopback 场景分开，不代表真实模型、系统中文 IME、长期后台或低配设备已验收。

本轮浏览器保留 10 张原生 PNG 证据，包括隐藏 JS 结果（`artifacts/android-desktop-v07/browser-native-hidden-js-result.png`）、同页重挂载（`artifacts/android-desktop-v07/browser-native-remounted-same-page.png`）和空正文 HTTP 404（`artifacts/android-desktop-v07/browser-native-real-http404-empty.png`）。设备日志明确未验证系统 IME 注入或实际 OS 后台切换，不能扩大为已完成中文输入或系统续跑。

## 历史 0.6.0+2006

以下只证明 **v4 Xfce 核心桌面与当时最终 APK**，不代替 0.7.0 浏览器、办公应用或 v6 环境验收。

| 检查 | 0.6 历史结果 |
| --- | --- |
| 完整 `tool/check` | Dart 208（核心/网关 38、平台/应用 170）、Python 12，格式与静态分析通过；另 2 项截图默认跳过 |
| Android JVM | 56/56 通过 |
| API 37 ARM64 原生集成 | 21/21：Xfce 桌面 3、既有回归 18（容器 7、Linux/Python 8、存储/文档 3） |
| 历史资源 | 198 项运行资源、152 项许可/来源文件、178 个桌面 APK、144 个桌面源码来源及配方已核对 |
| 历史人工复核 | 聊天电脑卡进入 Xfce、Thunar、短时最近任务切换后恢复同一窗口；不证明长期后台、锁屏或 4 GB 目标 |

记录见结构化结果（`artifacts/android-desktop-v06/integration-results.json`）、验收报告（`artifacts/android-desktop-v06/VERIFICATION.md`）、人工记录（`artifacts/android-desktop-v06/manual-apk-check.json`）和包体校验（`artifacts/android-desktop-v06/apk-verification.json`）。绑定注入的生命周期事件不等于系统后台任务调度；当时也未发送真实模型请求。

## 更早的历史证据

| 版本 | 记录与限制 |
| --- | --- |
| 0.5.0 图形桌面 | Dart 198、Python 12、JVM 51；桌面 3/3 与既有回归 18/18。见历史报告（`artifacts/android-desktop/VERIFICATION.md`）与包体校验（`artifacts/android-desktop/apk-verification.json`），不证明后续 Xfce/办公/浏览器 |
| 0.4.0 文件工作台 | Dart 160、Python 12、JVM 47；设备 18/18，最终 APK HTML 编辑/静态预览记录见历史报告（`artifacts/android-container/VERIFICATION.md`） |
| 0.3.0 Python | Linux 8/8、原生存储/文档 3/3；Dart 125、Python 12、JVM 36。见历史报告（`artifacts/android-python/VERIFICATION.md`） |
| 0.2.0 终端 | APK 安装、手动终端与键盘 smoke，见历史报告（`artifacts/android-linux/VERIFICATION.md`） |
| iOS 早期模拟器构建 | 曾完成 Debug 编译；未接 iSH、本地推理或本轮浏览器，不能代替双端验收 |

## 早期版本列出的待验事项

- **完整共控：**真实视觉供应商、中文输入法、模型制作文件→GUI 打开→用户修改→模型重新观察继续，以及浏览器与办公混合任务。
- **本地模型与低配：**llama.cpp、候选模型、下载与调度，4 GB 整机内存和约 5 秒基础响应均未实测。
- **双端与后台：**iSH、iPhone 真机、Android 前台服务、锁屏、回收与步骤恢复；查看器释放不能替代这些关卡。
- **文档与知识：**iOS 导入导出的设备验收、语义检索真机与跨设备迁移；LibreOffice GUI 不是宿主文档导出服务的替代验收。
- **分发与边界：**完整对应源码分发包、其他设备/ROM、PRoot 权限边界与任意 Shell 行为；不把文件 API 的路径拒绝称为强隔离。

各项实测进度见[分阶段任务清单](../TASK_PLAN.md#7-分阶段任务清单)。M0 与完整 M1-D 仍待双端与实体设备验收。
