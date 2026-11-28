// SPDX-License-Identifier: GPL-3.0-only
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perant/src/application/workspace_controller.dart';
import 'package:perant/src/data/credential_store.dart';
import 'package:perant/src/data/workspace_state.dart';
import 'package:perant/src/presentation/container_screen.dart';
import 'package:perant/src/presentation/theme.dart';
import 'package:perant_platform/perant_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dev.perant/container-ui-test');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late String content;
  late String hash;
  late List<MethodCall> calls;
  late bool installed;
  late bool supported;
  late String filename;

  Map<String, Object?> file(String path) => {
    'path': path,
    'content': content,
    'sha256': hash,
    'sizeBytes': utf8.encode(content).length,
  };

  setUp(() {
    content = '# Original';
    hash = 'a' * 64;
    calls = [];
    installed = true;
    supported = true;
    filename = 'notes.md';
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final args = call.arguments is Map ? call.arguments! as Map : const {};
      switch (call.method) {
        case 'getCapabilities':
          final available = {'available': supported, 'reason': 'fixture'};
          return {
            'schemaVersion': 1,
            'platform': 'android',
            'systemVersion': 'fixture',
            'nativeBridgeAvailable': true,
            'linux': available,
            'localInference': {'available': false, 'reason': 'fixture'},
            'backgroundTasks': {'available': false, 'reason': 'fixture'},
          };
        case 'getLinuxStatus':
          return {
            'supported': supported,
            'installed': installed,
            if (!installed) 'workspaceAvailable': true,
            'active': false,
            'distribution': 'Alpine',
            'version': 'fixture',
            'workspace': '/workspace',
            'reason': 'fixture',
            'pythonAvailable': installed,
            if (installed) 'pythonVersion': '3.14.10',
          };
        case 'listLinuxDirectory':
          return {
            'path': '/workspace',
            'truncated': false,
            'entries': [
              {
                'name': filename,
                'path': '/workspace/$filename',
                'isDirectory': false,
                'sizeBytes': utf8.encode(content).length,
                'modifiedAtEpochMs': 1,
              },
            ],
          };
        case 'readLinuxFile':
          return file(args['path']! as String);
        case 'writeLinuxFile':
          if (args['expectedSha256'] != hash) {
            throw PlatformException(
              code: 'file_conflict',
              message: '文件已被修改，请重新读取后合并更改。',
            );
          }
          content = args['content']! as String;
          hash = 'c' * 64;
          return file(args['path']! as String);
        case 'createLinuxDirectory':
          return null;
      }
      throw PlatformException(code: 'unexpected', message: call.method);
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<WorkspaceController> launch(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = WorkspaceController(
      persistence: MemoryWorkspacePersistence(),
      credentials: MemoryCredentialStore(),
      bridge: PerantPlatformBridge(methodChannel: channel),
    );
    await controller.initialize();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: perantTheme(),
        home: ContainerScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('shared files open before Linux installation', (tester) async {
    installed = false;
    await launch(tester, 390);
    expect(find.text('初始化 Linux'), findsOneWidget);
    await tester.tap(find.text('notes.md'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('container-file-content')),
    );
    expect(field.controller!.text, content);
    expect(calls.any((call) => call.method == 'initializeLinux'), isFalse);
  });

  testWidgets(
    'a historical task opens only its recorded file on a narrow screen',
    (tester) async {
      final controller = await launch(tester, 320);
      final now = DateTime.now();
      ContainerAction receipt(
        String id,
        String task, {
        WorkspaceWrite? write,
      }) => ContainerAction(
        id: id,
        taskId: task,
        conversationId: 'earlier',
        tool: 'container_write_file',
        summary: id,
        status: ContainerActionStatus.interrupted,
        createdAt: now,
        updatedAt: now,
        expectedWrite: write,
      );
      controller.state.containerActions.addAll([
        receipt('另一项任务', 'other'),
        receipt('只有旧日志 /workspace/other.md', 'past'),
        receipt(
          '写入纪要',
          'past',
          write: (path: '/workspace/notes.md', sha256: 'b' * 64),
        ),
      ]);
      calls.clear();
      await tester.pumpWidget(
        MaterialApp(
          theme: perantTheme(),
          home: ContainerScreen(
            key: const ValueKey('history'),
            controller: controller,
            taskId: 'past',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('另一项任务'), findsNothing);
      expect(find.textContaining('只有旧日志'), findsOneWidget);
      expect(find.text('核对工作文件'), findsOneWidget);
      expect(calls, isEmpty);
      await tester.tap(find.text('核对工作文件'));
      await tester.pumpAndSettle();
      expect(find.text('打开时，文件内容与这一步的预期不同。'), findsOneWidget);
      expect(calls.single.method, 'readLinuxFile');
      expect((calls.single.arguments as Map)['path'], '/workspace/notes.md');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('saved pages open their own current file from task history', (
    tester,
  ) async {
    final controller = await launch(tester, 320);
    const path = '/workspace/web-12345678-1234-4321-8765-123456789abc.md';
    const oldPath = '/workspace/web-87654321-1234-4321-8765-123456789abc.md';
    String receipt(
      String path,
      String digest, {
      bool ok = true,
      String title = '表单说明',
    }) =>
        jsonEncode({'ok': ok, 'path': path, 'sha256': digest, 'title': title});
    final saved = ContainerAction(
      id: 'recent',
      taskId: 'past',
      conversationId: 'earlier',
      tool: 'browser_save_page',
      summary: '保存网页',
      status: ContainerActionStatus.succeeded,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      expectedWrite: (path: path, sha256: hash),
      output: receipt(path, hash, title: '会议资料'),
    );
    final oldReceipt = {
      ...saved.toJson(),
      'id': 'legacy',
      'expectedWrite': null,
      'output': receipt(oldPath, 'b' * 64),
    };
    for (final output in [
      '摘录回执已截断',
      receipt(oldPath, hash),
      receipt(path, hash, title: '  '),
    ]) {
      final page = ContainerAction.fromJson({
        ...saved.toJson(),
        'output': output,
      }).savedBrowserPage;
      expect(page?.file, saved.expectedWrite);
      expect(page?.title, isNull);
    }
    for (final change in [
      {'status': 'failed'},
      {'tool': 'browser_action'},
      {'output': '保存了 $oldPath'},
      {'output': receipt(oldPath, hash, ok: false)},
      {'output': receipt('/workspace/other.md', hash)},
      {'output': receipt(oldPath, 'unknown')},
    ]) {
      expect(
        ContainerAction.fromJson({...oldReceipt, ...change}).savedBrowserPage,
        isNull,
      );
    }
    controller.state.containerActions.addAll([
      saved,
      ContainerAction.fromJson(oldReceipt),
    ]);
    calls.clear();
    await tester.pumpWidget(
      MaterialApp(
        theme: perantTheme(),
        home: ContainerScreen(
          key: const ValueKey('saved-pages'),
          controller: controller,
          taskId: 'past',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    expect(find.text('会议资料'), findsOneWidget);
    expect(find.text('表单说明'), findsOneWidget);
    for (final (id, target, match) in [
      ('recent', path, '一致'),
      ('legacy', oldPath, '不同'),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byKey(ValueKey(id)),
          matching: find.text('打开网页摘录'),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls.single.method, 'readLinuxFile');
      expect((calls.single.arguments as Map)['path'], target);
      expect(find.text('打开时，文件内容与这一步的预期$match。'), findsOneWidget);
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('container-file-content')),
      );
      expect(field.controller!.text, content);
      await tester.tap(find.byTooltip('返回'));
      await tester.pumpAndSettle();
      calls.clear();
    }
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('container file workspace fits Android width $width', (
      tester,
    ) async {
      await launch(tester, width);
      expect(find.text('notes.md'), findsOneWidget);
      expect(find.text('查看模型电脑'), findsOneWidget);
      expect(find.byTooltip('打开容器终端'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('操作记录'));
      await tester.pumpAndSettle();
      expect(find.textContaining('模型的文件操作和命令会记录在这里'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('workspace-only device lists an excerpt by its saved title', (
    tester,
  ) async {
    supported = false;
    installed = false;
    filename = 'web-12345678-1234-4321-8765-123456789abc.md';
    final controller = await launch(tester, 320);
    final now = DateTime.utc(2026);
    controller.state.containerActions.add(
      ContainerAction(
        id: 'saved',
        taskId: 'past',
        conversationId: 'previous-chat',
        tool: 'browser_save_page',
        summary: '保存网页文字',
        status: ContainerActionStatus.succeeded,
        createdAt: now,
        updatedAt: now,
        output: jsonEncode({
          'ok': true,
          'path': '/workspace/$filename',
          'sha256': 'b' * 64,
          'title': '归档的会议材料',
        }),
      ),
    );
    await tester.tap(find.byTooltip('刷新工作文件'));
    await tester.pumpAndSettle();
    expect(find.text('归档的会议材料'), findsOneWidget);
    expect(find.text(filename), findsNothing);
    expect(find.text('查看模型电脑'), findsNothing);
    expect(find.byTooltip('打开容器终端'), findsNothing);
    expect(calls.where((call) => call.method == 'readLinuxFile'), isEmpty);
    await tester.tap(find.text('归档的会议材料'));
    await tester.pumpAndSettle();
    final read = calls.singleWhere((call) => call.method == 'readLinuxFile');
    expect((read.arguments as Map)['path'], '/workspace/$filename');
    expect(find.text('打开时，文件内容与这一步的预期不同。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'user save uses the original file digest and preserves changes on conflict',
    (tester) async {
      final controller = await launch(tester, 390);
      await tester.tap(find.text('notes.md'));
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('container-file-content'));
      await tester.enterText(field, '# My unsaved work');
      await tester.pump();
      // A model changed the file after it was opened; never overwrite silently.
      content = '# Updated by model';
      hash = 'b' * 64;
      await tester.tap(find.byTooltip('保存到 Linux'));
      await tester.pumpAndSettle();
      expect(content, '# Updated by model');
      expect(find.textContaining('当前编辑内容已保留'), findsOneWidget);
      expect(
        tester.widget<TextField>(field).controller!.text,
        '# My unsaved work',
      );
      expect(controller.manualTerminalActive, isFalse);
      final write = calls.lastWhere((call) => call.method == 'writeLinuxFile');
      expect((write.arguments as Map)['expectedSha256'], 'a' * 64);
      await tester.tap(find.text('读取最新版本').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, '读取最新版本'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(field).controller!.text,
        '# Updated by model',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('editing and Markdown preview use the same actual file content', (
    tester,
  ) async {
    await launch(tester, 390);
    await tester.tap(find.text('notes.md'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('container-file-content')),
      '# Shared edit\n\nHello',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('保存到 Linux'));
    await tester.pumpAndSettle();
    expect(content, '# Shared edit\n\nHello');
    await tester.tap(find.byTooltip('预览文件'));
    await tester.pumpAndSettle();
    expect(find.text('Shared edit'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
