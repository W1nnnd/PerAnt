// SPDX-License-Identifier: GPL-3.0-only
import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perant_core/perant_core.dart';

import '../application/device_inference.dart';
import '../application/local_document_work.dart';
import '../application/workspace_controller.dart';
import '../data/gguf_models.dart';
import '../data/library_search.dart';
import 'document_editor.dart';
import 'install_storage.dart';
import 'theme.dart';

class LocalModelScreen extends StatefulWidget {
  const LocalModelScreen({
    super.key,
    required this.controller,
    this.work,
    this.initialModelId,
    this.initialContext = 2048,
    this.title = '本地中文模型',
  });
  final WorkspaceController controller;
  final LocalDocumentWork? work;
  final String? initialModelId;
  final int initialContext;
  final String title;
  @override
  State<LocalModelScreen> createState() => _LocalModelScreenState();
}

class _LocalModelScreenState extends State<LocalModelScreen>
    with WidgetsBindingObserver {
  final runtime = DeviceInference();
  final question = TextEditingController();
  DeviceModel model = DeviceModel.small;
  int contextSize = 2048, received = 0;
  bool? installed;
  bool busy = false, loaded = false, stopped = false;
  String message = '', reply = '';
  String? systemNotice;
  bool releasingForSystem = false;
  String? requestId;
  bool runningPython = false;
  LocalProposal? proposal;
  List<LibraryHit> hits = [];

  @override
  void initState() {
    super.initState();
    model =
        DeviceModel.values
            .where((m) => m.id == widget.initialModelId)
            .firstOrNull ??
        DeviceModel.small;
    contextSize = widget.initialContext;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final target = model;
    try {
      final found = await target.installed();
      if (mounted && model == target) setState(() => installed = found);
    } catch (_) {
      if (mounted && model == target)
        setState(() {
          installed = false;
          message = '模型目录读取失败。';
        });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_releaseForSystem('已释放模型，回到前台可重新加载。'));
    }
  }

  @override
  void didHaveMemoryPressure() {
    unawaited(_releaseForSystem('设备内存紧张，已释放模型。可重新加载并继续已保存的纪要。'));
  }

  Future<void> _releaseForSystem(String notice) async {
    if (releasingForSystem ||
        systemNotice != null ||
        (!loaded && requestId == null))
      return;
    setState(() {
      releasingForSystem = true;
      stopped = true;
      loaded = false;
      proposal = null;
      systemNotice = '正在释放本地模型…';
    });
    try {
      await runtime.unload();
      if (mounted) setState(() => systemNotice = notice);
    } catch (_) {
      if (mounted) setState(() => systemNotice = '模型释放失败，请关闭此页后重试。');
    } finally {
      if (mounted) setState(() => releasingForSystem = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stopped = true;
    if (runningPython) widget.controller.cancelActiveTask();
    unawaited(runtime.unload());
    question.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (busy || releasingForSystem) return;
    setState(() {
      busy = true;
      stopped = false;
      message = '';
      systemNotice = null;
    });
    try {
      await operation();
    } on FormatException catch (e) {
      if (mounted) setState(() => message = e.message);
    } catch (_) {
      if (mounted)
        setState(
          () => message = stopped ? '已停止。' : '操作失败。请检查模型文件、可用空间或缩短输入后重试。',
        );
    } finally {
      if (mounted)
        setState(() {
          busy = false;
          requestId = null;
        });
    }
  }

  Future<void> _install(bool fromFile) => _run(() async {
    final spec = model;
    received = 0;
    void progress(int n) {
      if (mounted && (n == spec.bytes || n - received >= 1048576))
        setState(() => received = n);
    }

    if (fromFile) {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['gguf'],
      );
      if (file == null || !mounted) return;
      await spec.install(
        file.readAsByteStream(),
        availableBytes: widget.controller.bridge.availableStorageBytes,
        stopped: () => stopped,
        progress: progress,
      );
    } else {
      await spec.download(
        stopped: () => stopped,
        progress: progress,
        availableBytes: widget.controller.bridge.availableStorageBytes,
      );
    }
    if (mounted)
      setState(() {
        installed = true;
        message = '文件已通过 SHA-256 校验。';
      });
  });

  Future<void> _load() => _run(() async {
    requestId = 'load';
    await runtime.load(
      LocalModelConfiguration(
        modelId: model.id,
        modelFile: (await model.file()).uri,
        contextTokens: contextSize,
      ),
    );
    if (!mounted || stopped) {
      await runtime.unload();
      return;
    }
    setState(() => loaded = true);
  });

  Future<void> _ask(bool command) => _run(() async {
    final input = question.text.trim();
    if (input.isEmpty) return;
    FocusScope.of(context).unfocus();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    setState(() {
      requestId = id;
      reply = '';
      proposal = null;
      hits = [];
    });
    if (command) {
      final result = await proposeLocalAction(runtime, input, id);
      if (!mounted || stopped) return;
      setState(() {
        proposal = result;
        message = result.action == LocalAction.clarify
            ? '请说明是查资料还是建笔记，并用「」标出关键词或笔记原文。'
            : '';
      });
      return;
    }
    var done = false;
    await for (final event in runtime.generate(
      ModelRequest(
        id: id,
        taskId: id,
        maxOutputTokens: 256,
        messages: [
          ModelMessage(role: ModelRole.system, content: '用简洁中文回答用户这次提问。'),
          ModelMessage(role: ModelRole.user, content: input),
        ],
      ),
    )) {
      if (!mounted || stopped) continue;
      if (event.type == ModelEventType.textDelta)
        setState(() => reply += event.text!);
      if (event.type == ModelEventType.completed) {
        done = true;
        if (event.finishReason == 'length')
          setState(() => message = '回答达到本轮输出上限。');
      }
    }
    if (mounted && !done && stopped) setState(() => message = '已停止生成。');
  });

  Future<MarkdownDocument?> _pythonNote(String value) async {
    runningPython = true;
    try {
      return await widget.controller.generateLocalMarkdown(
        title: '本地笔记',
        text: value,
      );
    } finally {
      runningPython = false;
    }
  }

  Future<void> _apply({bool usePython = false}) => _run(() async {
    final selected = proposal;
    if (selected == null) return;
    if (selected.action == LocalAction.search) {
      final store = widget.controller.persistence;
      if (store is! PassageSearch) throw const FormatException('当前工作区不支持资料检索。');
      final found = await (store as PassageSearch).searchPassages(
        selected.argument,
      );
      if (mounted)
        setState(() {
          hits = found;
          proposal = null;
          message = '找到 ${found.length} 个片段';
        });
    } else if (selected.action == LocalAction.note) {
      await runtime.unload();
      if (!mounted) return;
      setState(() => loaded = false);
      final doc = usePython
          ? await _pythonNote(selected.argument)
          : await widget.controller.createDocument(
              title: '本地笔记',
              markdown: selected.argument,
            );
      if (!mounted) return;
      if (doc == null)
        throw FormatException(widget.controller.error ?? '本地整理未完成。');
      setState(() {
        proposal = null;
        message = '笔记草稿已保存。';
      });
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              DocumentEditor(controller: widget.controller, document: doc),
        ),
      );
    }
  });

  Future<void> _process() => _run(() async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    requestId = id;
    final result = await widget.work!(runtime, id, () => stopped || !mounted, (
      value,
    ) {
      if (mounted) setState(() => message = value);
    });
    await runtime.unload();
    if (!mounted) return;
    if (stopped) {
      setState(() => loaded = false);
    } else {
      Navigator.of(context).pop(result);
    }
  });

  List<Widget> _actions() {
    if (installed == null || releasingForSystem) return const [];
    final outline = OutlinedButton.styleFrom(padding: const EdgeInsets.all(12));
    if (busy) {
      return [
        OutlinedButton(
          style: outline,
          onPressed: stopped
              ? null
              : () {
                  setState(() => stopped = true);
                  if (runningPython) widget.controller.cancelActiveTask();
                  if (requestId != null) unawaited(runtime.cancel(requestId!));
                },
          child: Text(stopped ? '正在停止…' : '停止'),
        ),
      ];
    }
    if (installed == false) {
      return [
        OutlinedButton(
          style: outline,
          onPressed: () => _install(true),
          child: const Text('导入文件'),
        ),
        FilledButton(
          onPressed: () => _install(false),
          child: const Text('下载模型'),
        ),
      ];
    }
    if (!loaded) {
      return [FilledButton(onPressed: _load, child: const Text('加载到内存'))];
    }
    if (widget.work != null) {
      return [FilledButton(onPressed: _process, child: const Text('开始在本机处理'))];
    }
    final hasInput = question.text.trim().isNotEmpty;
    return [
      OutlinedButton(
        style: outline,
        onPressed: hasInput ? () => _ask(true) : null,
        child: const Text('识别指令'),
      ),
      FilledButton(
        onPressed: hasInput ? () => _ask(false) : null,
        child: const Text('离线回答'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final actions = _actions();
    final locked = busy || releasingForSystem;
    final canAsk = loaded && widget.work == null;
    final status = loaded
        ? '模型已加载'
        : switch (installed) {
            null => '正在检查模型文件…',
            false when busy && received == model.bytes => '正在校验模型文件…',
            false when busy => '正在准备模型文件…',
            false => '模型尚未安装',
            true when busy && requestId == 'load' => '正在加载模型…',
            true => '模型已安装',
          };
    final content = [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: PerantColors.soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(status, style: Theme.of(context).textTheme.titleMedium),
            if (loaded)
              Text(
                '${model.id} · ${runtime.contextSize ~/ 1024}K 上下文',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (busy && installed == false) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: received == 0 ? null : received / model.bytes,
                semanticsLabel: '模型安装进度',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (!loaded) ...[
        DropdownButtonFormField<DeviceModel>(
          isExpanded: true,
          initialValue: model,
          decoration: const InputDecoration(labelText: '模型'),
          items: [
            for (final spec in DeviceModel.values)
              DropdownMenuItem(
                value: spec,
                child: Text(spec.id, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: locked
              ? null
              : (value) {
                  if (value != null) {
                    setState(() {
                      model = value;
                      installed = null;
                      received = 0;
                      message = '';
                    });
                    unawaited(_refresh());
                  }
                },
        ),
        const SizedBox(height: 12),
        if (installed == true)
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: contextSize,
            decoration: const InputDecoration(labelText: '上下文'),
            items: [
              for (final n in [2048, 4096])
                DropdownMenuItem(value: n, child: Text('$n tokens')),
            ],
            onChanged: locked
                ? null
                : (value) {
                    if (value != null) setState(() => contextSize = value);
                  },
          )
        else if (installed == false)
          InstallStorage(
            key: ValueKey(model),
            bridge: widget.controller.bridge,
            estimate:
                '完整模型需 ${(model.bytes / 1e6).ceil()} MB。下载支持续传。导入 GGUF 会将文件复制到应用目录。',
          ),
      ],
      if (canAsk)
        TextField(
          controller: question,
          enabled: !busy,
          maxLines: 3,
          maxLength: 2000,
          decoration: const InputDecoration(
            labelText: '本机输入',
            hintText: '例如，查找资料「会议安排」',
          ),
          onChanged: (_) => setState(() {
            proposal = null;
            hits = [];
          }),
        ),
      if (systemNotice != null || message.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Semantics(
            liveRegion: true,
            child: Text(systemNotice ?? message),
          ),
        ),
      if (reply.isNotEmpty) SelectableText(reply),
      if (proposal != null && proposal!.action != LocalAction.clarify) ...[
        SelectableText(proposal!.argument),
        FilledButton(
          onPressed: busy ? null : () => _apply(),
          child: Text(
            proposal!.action == LocalAction.note ? '确认创建笔记' : '确认搜索资料',
          ),
        ),
        if (proposal!.action == LocalAction.note &&
            widget.controller.capabilities?.linux.available == true)
          TextButton(
            onPressed: busy ? null : () => _apply(usePython: true),
            child: const Text('用本地 Linux Python 整理成笔记'),
          ),
      ],
      for (final hit in hits)
        ListTile(
          title: Text(hit.title),
          subtitle: Text(
            hit.excerpt,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () async {
            final doc = widget.controller.state.documents
                .where(
                  (d) => d.id == hit.documentId && d.revision == hit.revision,
                )
                .firstOrNull;
            if (doc == null) {
              setState(() => message = '资料已更新，请重新查找。');
              return;
            }
            await runtime.unload();
            try {
              await doc.currentVersion.loadText();
            } catch (_) {
              if (mounted)
                setState(() {
                  loaded = false;
                  message = '资料已变化，请重新检索。';
                });
              return;
            }
            if (!context.mounted) return;
            setState(() => loaded = false);
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => DocumentEditor(
                  controller: widget.controller,
                  document: doc,
                  matchOffset: hit.offset,
                  matchQuery: hit.excerpt,
                ),
              ),
            );
          },
        ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (canAsk)
            IconButton(
              tooltip: '释放内存',
              onPressed: locked
                  ? null
                  : () => _run(() async {
                      await runtime.unload();
                      if (mounted) setState(() => loaded = false);
                    }),
              icon: const Icon(Icons.eject),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: content,
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      spacing: 8,
                      children: [
                        for (final action in actions) Expanded(child: action),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
