// SPDX-License-Identifier: MIT
import 'dart:async';
import 'dart:convert';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perant/src/application/workspace_controller.dart';
import 'package:perant/src/data/credential_store.dart';
import 'package:perant/src/data/portable_documents.dart';
import 'package:perant/src/data/workspace_state.dart';
import 'package:perant/src/perant_app.dart';
import 'package:perant/src/presentation/desktop_screen.dart';
import 'package:perant_core/perant_core.dart';
import 'package:perant_gateway/perant_gateway.dart';
import 'package:perant_platform/perant_platform.dart' show PlatformCapabilities;

final class _BackupSelector extends FileSelectorPlatform {
  _BackupSelector(this.file);

  final XFile file;

  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => file;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final runtimeCalls = <String>[];
  const capabilities = {
    'schemaVersion': 1,
    'platform': 'test',
    'systemVersion': 'test',
    'nativeBridgeAvailable': true,
    'linux': {
      'available': true,
      'reason': 'Available in the navigation fixture',
    },
    'localInference': {
      'available': false,
      'reason': 'Not connected in this test',
    },
    'backgroundTasks': {
      'available': false,
      'reason': 'Not connected in this test',
    },
  };
  const unavailableReason = 'Linux became unavailable when the desktop opened';
  setUp(() {
    runtimeCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dev.perant/runtime'), (
          call,
        ) async {
          runtimeCalls.add(call.method);
          if (call.method == 'getLinuxStatus') {
            return {
              'supported': false,
              'installed': false,
              'active': false,
              'distribution': 'unavailable',
              'version': 'unavailable',
              'workspace': '/workspace',
              'reason': unavailableReason,
            };
          }
          if (call.method == 'stopLinuxDesktop') return null;
          return capabilities;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.perant/runtime/events'),
          (call) async {
            if (call.method == 'listen') {
              scheduleMicrotask(() {
                unawaited(
                  TestDefaultBinaryMessengerBinding
                      .instance
                      .defaultBinaryMessenger
                      .handlePlatformMessage(
                        'dev.perant/runtime/events',
                        const StandardMethodCodec().encodeSuccessEnvelope({
                          'type': 'bridgeAttached',
                          'emittedAtEpochMs': 1,
                          'payload': capabilities,
                        }),
                        (_) {},
                      ),
                );
              });
            }
            return null;
          },
        );
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.perant/runtime'),
          null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.perant/runtime/events'),
          null,
        );
  });
  Future<WorkspaceController> launch(
    WidgetTester tester,
    Size size, {
    WorkspaceState? initialState,
    OpenAiGateway? gateway,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final persistence = MemoryWorkspacePersistence();
    if (initialState != null) persistence.snapshot = initialState.toJson();
    final controller = WorkspaceController(
      persistence: persistence,
      credentials: MemoryCredentialStore(),
      gateway: gateway,
    );
    await controller.initialize();
    addTearDown(controller.dispose);
    await tester.pumpWidget(PerantApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> openMenuItem(WidgetTester tester, String title) async {
    await tester.tap(find.byTooltip('菜单'));
    await tester.pumpAndSettle();
    final item = find.text(title);
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  testWidgets('task history reads the latest saved page for the tapped task', (
    tester,
  ) async {
    final c = await launch(tester, const Size(320, 900));
    final now = DateTime.utc(2026);
    const heading = '打开同一个站点';
    const latestPath = '/workspace/web-12345678-1234-4321-8765-123456789abc.md';
    for (final id in ['article', 'form']) {
      c.state.tasks.add(
        TaskRecord(
          id: id,
          title: heading,
          createdAt: now,
          status: id == 'article'
              ? TaskStatus.interrupted
              : TaskStatus.completed,
        ),
      );
    }
    for (final (id, title, path) in [
      (
        'article',
        '首次保存',
        '/workspace/web-11111111-1234-4321-8765-123456789abc.md',
      ),
      (
        'form',
        '表单说明',
        '/workspace/web-22222222-1234-4321-8765-123456789abc.md',
      ),
      ('article', '会议资料', latestPath),
    ]) {
      c.state.containerActions.add(
        ContainerAction(
          id: title,
          taskId: id,
          conversationId: id,
          tool: 'browser_save_page',
          summary: '保存当前网页正文到工作区',
          status: ContainerActionStatus.succeeded,
          createdAt: now,
          updatedAt: now,
          output: jsonEncode({
            'ok': true,
            'path': path,
            'sha256': 'a' * 64,
            'title': title,
          }),
        ),
      );
    }
    await openMenuItem(tester, '任务与操作记录');
    expect(find.text('会议资料'), findsOneWidget);
    expect(find.text('表单说明'), findsOneWidget);
    expect(find.text('首次保存'), findsNothing);
    expect(find.text(heading), findsNWidgets(2));
    expect(find.text('查看任务操作'), findsNWidgets(2));
    expect(find.text('阅读网页摘录'), findsNWidgets(2));
    expect(find.text('已中断'), findsOneWidget);
    expect(runtimeCalls, isNot(contains('readLinuxFile')));

    final reads = <String>[];
    const edited = '# 最新会议记录';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('dev.perant/runtime'), (
          call,
        ) async {
          expect(call.method, 'readLinuxFile');
          final path = (call.arguments as Map)['path'] as String;
          reads.add(path);
          return {
            'path': path,
            'content': edited,
            'sha256': 'b' * 64,
            'sizeBytes': utf8.encode(edited).length,
          };
        });
    await tester.tap(find.text('阅读网页摘录').last);
    await tester.pumpAndSettle();
    expect(reads, [latestPath]);
    expect(find.byTooltip('编辑文件'), findsOneWidget);
    expect(find.text('最新会议记录', findRichText: true), findsOneWidget);
    expect(find.text('打开时，文件内容与这一步的预期不同。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reopen and discard a saved meeting from the files page', (
    tester,
  ) async {
    final c = await launch(tester, const Size(360, 680));
    final doc = await c.createDocument(title: '预算底稿', markdown: '费用已复核。');
    final progress = await c.beginMeeting([doc], 'Qwen3.5-0.8B', 'fixed', 2048);
    await c.saveMeetingStep(progress, 0, '费用已复核');
    await tester.tap(find.byTooltip('文件'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('整理纪要'));
    await tester.pumpAndSettle();
    expect(find.text('上次已保存 1 个归纳步骤'), findsOneWidget);
    expect(find.text('继续本地归纳'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('清除进度'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保留'));
    await tester.pumpAndSettle();
    expect(c.state.currentMeeting!.steps.length, 1);
    await tester.tap(find.text('清除进度'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('清除'));
    await tester.pumpAndSettle();
    expect(c.state.currentMeeting, isNull);
    expect(c.documents.single.markdown, '费用已复核。');
    expect(find.text('用本地模型归纳'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 360.0, 390.0, 430.0, 1024.0, 1440.0]) {
    testWidgets('single-column three-navigation workbench fits width $width', (
      tester,
    ) async {
      await launch(tester, Size(width, 900));
      expect(find.text('嗨，我是小蚁。'), findsOneWidget);
      expect(find.byTooltip('发送消息'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('文件'));
      await tester.pumpAndSettle();
      expect(find.text('还没有资料'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('电脑'));
      await tester.pumpAndSettle();
      expect(find.text('我们的工作区'), findsOneWidget);
      expect(find.text('查看电脑'), findsOneWidget);
      expect(
        runtimeCalls.where((method) => method.contains('Desktop')),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
      await openMenuItem(tester, '任务与操作记录');
      expect(find.text('还没有任务记录'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await openMenuItem(tester, '模型与偏好设置');
      expect(find.text('连接你的模型'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('对话'));
      await tester.pumpAndSettle();
      expect(find.text('嗨，我是小蚁。'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'compact welcome exposes starters and only offers refresh for chat',
    (tester) async {
      await launch(tester, const Size(360, 640));
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      addTearDown(tester.view.resetPadding);
      await tester.pumpAndSettle();
      final refresh = find.byTooltip('换一组开场');
      final last = find.text('先轻松一下');
      expect(last.hitTestable(), findsOneWidget);
      final tile = find.ancestor(of: last, matching: find.byType(ListTile));
      final viewport = find.ancestor(
        of: last,
        matching: find.byType(SingleChildScrollView),
      );
      expect(
        tester.getBottomLeft(tile).dy,
        lessThanOrEqualTo(tester.getBottomLeft(viewport).dy),
      );
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(find.text('换个角度想想').hitTestable(), findsOneWidget);
      await tester.tap(find.text('一起做事'));
      await tester.pumpAndSettle();
      expect(refresh, findsNothing);
      expect(find.text('保存一页网页').hitTestable(), findsOneWidget);
      await tester.tap(find.text('聊一会儿'));
      await tester.pumpAndSettle();
      expect(find.text('换个角度想想'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'file tabs keep local search with its library and preserve the query',
    (tester) async {
      final controller = await launch(tester, const Size(320, 640));
      controller.capabilities = PlatformCapabilities.unsupported(
        platform: 'test',
        reason: 'Linux unavailable',
      );
      await controller.createDocument(title: '读书笔记', markdown: '访谈记录在这里。');
      await controller.createDocument(title: '周报', markdown: '本周工作已完成。');
      await tester.tap(find.byTooltip('文件'));
      await tester.pumpAndSettle();
      final search = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.hintText == '搜索文件名称或正文',
      );
      await tester.enterText(search, '访谈');
      await tester.pumpAndSettle();
      expect(find.text('1 条搜索结果'), findsOneWidget);
      expect(find.text('读书笔记'), findsOneWidget);
      await tester.tap(find.text('电脑工作区'));
      await tester.pumpAndSettle();
      expect(search, findsNothing);
      expect(find.text('新建'), findsNothing);
      expect(find.text('打开工作文件').hitTestable(), findsOneWidget);
      expect(find.text('查看 Linux 桌面'), findsNothing);
      await tester.tap(find.text('文档资料'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(search).controller!.text, '访谈');
      expect(find.text('1 条搜索结果'), findsOneWidget);
      await tester.tap(find.byTooltip('清除搜索'));
      await tester.pumpAndSettle();
      expect(find.text('2 份本机文档'), findsOneWidget);
      expect(find.text('新建').hitTestable(), findsOneWidget);
      expect(find.text('导入').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('phone composer stays above the keyboard without navigation', (
    tester,
  ) async {
    await launch(tester, const Size(390, 844));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(find.byTooltip('发送消息'), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-0')), findsNothing);
    expect(find.byKey(const ValueKey('nav-1')), findsNothing);
    expect(find.byKey(const ValueKey('nav-2')), findsNothing);
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byKey(const ValueKey('chat-composer'))).bottom,
      lessThanOrEqualTo(844 - 300),
    );
  });

  testWidgets(
    'dismissing the IME restores navigation without discarding a focused draft',
    (tester) async {
      await launch(tester, const Size(390, 844));
      await tester.enterText(
        find.byKey(const ValueKey('chat-composer')),
        '保留这段草稿',
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(find.byTooltip('文件'), findsNothing);
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(find.byTooltip('对话'), findsOneWidget);
      expect(find.byTooltip('电脑'), findsOneWidget);
      expect(find.byTooltip('文件'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('chat-composer')))
            .controller!
            .text,
        '保留这段草稿',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'short landscape keyboard keeps the composer reachable inside SafeArea',
    (tester) async {
      tester.view.padding = const FakeViewPadding(top: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 24);
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await launch(tester, const Size(844, 390));
      await tester.enterText(
        find.byKey(const ValueKey('chat-composer')),
        '横屏输入仍然可用',
      );
      await tester.pumpAndSettle();
      final send = find.byTooltip('发送消息');
      expect(send.hitTestable(), findsOneWidget);
      expect(tester.getRect(send).top, greaterThanOrEqualTo(24));
      expect(tester.getRect(send).bottom, lessThanOrEqualTo(390 - 240));
      expect(find.byKey(const ValueKey('nav-0')), findsNothing);
      expect(find.byKey(const ValueKey('nav-1')), findsNothing);
      expect(find.byKey(const ValueKey('nav-2')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'computer navigation shows status without starting or observing a desktop',
    (tester) async {
      final controller = await launch(tester, const Size(320, 700));
      expect(find.byTooltip('电脑'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('nav-1'))).shortestSide,
        greaterThanOrEqualTo(48),
      );
      final before = List<String>.of(runtimeCalls);
      await tester.tap(find.byTooltip('电脑'));
      await tester.pumpAndSettle();
      expect(find.text('我们的工作区'), findsOneWidget);
      expect(find.byType(DesktopScreen), findsNothing);
      expect(controller.desktop.running, isFalse);
      expect(controller.desktop.viewerConnected, isFalse);
      expect(controller.desktop.frame, isNull);
      await tester.pump(const Duration(seconds: 30));
      expect(runtimeCalls, before);
      await tester.tap(find.byTooltip('文件'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('对话'));
      await tester.pumpAndSettle();
      expect(
        runtimeCalls.where((method) => method.contains('Desktop')),
        isEmpty,
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('nav-1')), findsNothing);
      expect(find.byTooltip('发送消息'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final entry in ['chat shortcut', 'computer workspace']) {
    testWidgets(
      'explicit desktop view from $entry safely notifies the listening shell',
      (tester) async {
        final controller = await launch(tester, const Size(390, 844));
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        // Keep the real listening shell mounted beneath the pushed route.
        // A standalone DesktopScreen fixture cannot reproduce this assertion.
        if (entry == 'chat shortcut') {
          await tester.tap(find.byTooltip('快捷指令'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('查看电脑'));
          await tester.tap(find.text('查看电脑'));
        } else {
          await tester.tap(find.byTooltip('电脑'));
          await tester.pumpAndSettle();
          expect(runtimeCalls, isNot(contains('getLinuxStatus')));
          await tester.tap(
            find.byKey(const ValueKey('computer-workspace-view-desktop')),
          );
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(DesktopScreen), findsOneWidget);
        expect(runtimeCalls, contains('getLinuxStatus'));
        expect(controller.desktop.busy, isFalse);
        expect(controller.desktop.error, unavailableReason);
        expect(controller.desktop.viewerConnected, isFalse);
        expect(runtimeCalls, isNot(contains('startLinuxDesktop')));
        Navigator.of(tester.element(find.byType(DesktopScreen))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(DesktopScreen), findsNothing);
        expect(
          find.text(entry == 'chat shortcut' ? '嗨，我是小蚁。' : '我们的工作区'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'menu sheet creates a new chat and preserves its previous conversation',
    (tester) async {
      final now = DateTime.utc(2026, 11, 13, 8);
      final controller = await launch(
        tester,
        const Size(390, 900),
        initialState: WorkspaceState(
          onboardingDismissed: true,
          conversations: [
            ConversationThread(id: 'main', title: '需求讨论', createdAt: now),
          ],
          messages: [
            ChatEntry(
              id: 'previous-message',
              role: ChatRole.user,
              text: '这段旧会话需要保留。',
              createdAt: now,
            ),
          ],
        ),
      );
      expect(find.text('这段旧会话需要保留。'), findsOneWidget);
      await tester.tap(find.byTooltip('菜单'));
      await tester.pumpAndSettle();
      expect(find.text('需求讨论'), findsOneWidget);
      await tester.tap(find.text('开始新对话'));
      await tester.pumpAndSettle();
      expect(controller.conversations, hasLength(2));
      expect(controller.activeConversation.id, isNot('main'));
      expect(controller.messages, isEmpty);
      expect(controller.state.messages, hasLength(1));
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('嗨，我是小蚁。'), findsOneWidget);
      await tester.tap(find.byTooltip('菜单'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('需求讨论'));
      await tester.pumpAndSettle();
      expect(controller.activeConversation.id, 'main');
      expect(find.text('这段旧会话需要保留。'), findsOneWidget);
      expect(controller.conversations, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'back closes the sheet before leaving a page or closing shortcuts',
    (tester) async {
      await launch(tester, const Size(390, 844));
      await tester.tap(find.byTooltip('电脑'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('菜单'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('我们的工作区'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('嗨，我是小蚁。'), findsOneWidget);
      await tester.tap(find.byTooltip('快捷指令'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('关闭快捷指令'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byTooltip('关闭快捷指令'), findsNothing);
      expect(find.byKey(const ValueKey('chat-composer')), findsOneWidget);
      expect(
        runtimeCalls.where((method) => method.contains('Desktop')),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a saved companion name updates the greeting and survives reopening',
    (tester) async {
      final controller = await launch(tester, const Size(390, 844));
      await openMenuItem(tester, '认识小蚁');
      final nameField = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == '怎么称呼小蚁',
      );
      await tester.ensureVisible(nameField);
      await tester.enterText(nameField, '阿蚁');
      await tester.tap(find.text('就这样认识你'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.state.companionName, '阿蚁');
      expect(find.text('嗨，我是阿蚁。'), findsOneWidget);
      final snapshot = await controller.persistence.load();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      final reopened = await launch(
        tester,
        const Size(390, 844),
        initialState: snapshot,
      );
      expect(reopened.state.companionName, '阿蚁');
      expect(find.text('嗨，我是阿蚁。'), findsOneWidget);
      await openMenuItem(tester, '认识小蚁');
      expect(tester.widget<TextField>(nameField).controller!.text, '阿蚁');
      await tester.tap(find.byTooltip('关闭弹层'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'persona save recovers automatically when an in-flight reply completes',
    (tester) async {
      final reply = Completer<http.Response>();
      var requests = 0;
      final response = http.Response(
        'data: {"choices":[{"index":0,"delta":{"role":"assistant","content":"完成了。"}}]}\n\n'
        'data: [DONE]\n\n',
        200,
        headers: {'content-type': 'text/event-stream; charset=utf-8'},
      );
      addTearDown(() {
        if (!reply.isCompleted) reply.complete(response);
      });
      final controller = await launch(
        tester,
        const Size(390, 844),
        gateway: OpenAiGateway(
          client: MockClient((_) {
            requests++;
            return reply.future;
          }),
        ),
      );
      await controller.configure(
        ProviderProfile(
          id: 'persona-busy-fixture',
          displayName: '离线测试服务',
          baseUrl: Uri.parse('https://example.invalid/v1'),
          protocol: ApiProtocol.chatCompletions,
          modelId: 'fixture-model',
          storageKeyRef: 'credential:persona-busy-fixture',
        ),
        'test-only-not-a-real-api-key',
      );
      final sending = controller.send('等待这条模拟回复', cloudApproved: true);
      await tester.pumpAndSettle();
      expect(controller.isSending, isTrue);
      expect(requests, 1);
      await openMenuItem(tester, '认识小蚁');
      final save = find.widgetWithText(FilledButton, '就这样认识你');
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.decoration?.labelText == '怎么称呼小蚁',
        ),
        '忙后小蚁',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      reply.complete(response);
      for (var attempt = 0; attempt < 100 && controller.isSending; attempt++) {
        // MockClient's stream completion can cross the fake clock boundary.
        // Keep pumping the modal's real controller notifications while it ends.
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(controller.isSending, isFalse);
      await sending;
      await tester.pumpAndSettle();
      expect(controller.messages.last.text, '完成了。');
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      await tester.tap(save);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.state.companionName, '忙后小蚁');
      expect(find.byType(BottomSheet), findsNothing);
      expect(requests, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'search jumps to the exact Chinese passage after supplementary characters',
    (tester) async {
      final controller = await launch(tester, const Size(390, 900));
      const body = '📄旧段落。第一处要找的是收款凭证。';
      await controller.createDocument(title: '财务笔记', markdown: body);
      await tester.tap(find.byTooltip('文件'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '收款');
      await tester.pumpAndSettle();
      await tester.tap(find.text('财务笔记'));
      await tester.pumpAndSettle();
      final editor = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(editor.selection.textInside(editor.text), '收款');
      expect(editor.selection.start, body.indexOf('收款'));
    },
  );

  testWidgets(
    'source review stays reachable and the answer can reopen its original revision',
    (tester) async {
      final requests = <String>[];
      final controller = await launch(
        tester,
        const Size(320, 680),
        gateway: OpenAiGateway(
          client: MockClient((r) async {
            requests.add(utf8.decode(r.bodyBytes));
            return http.Response(
              'data: {"choices":[{"delta":{"content":"已引用 [S1]"}}]}\n\ndata: [DONE]\n\n',
              200,
              headers: {'content-type': 'text/event-stream; charset=utf-8'},
            );
          }),
        ),
      );
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await controller.configure(
        ProviderProfile(
          id: 'source-test',
          displayName: '测试服务',
          baseUrl: Uri.parse('https://example.invalid/v1'),
          protocol: ApiProtocol.chatCompletions,
          modelId: 'test-model',
          storageKeyRef: 'source-test',
        ),
        'fixture-key',
      );
      final document = await controller.createDocument(
        title: '入账指南',
        markdown: '个人报销请在周五提交。',
      );
      await tester.tap(find.byTooltip('文件'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('资料工具'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('引用本机资料提问'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '什么时候报销？');
      await tester.enterText(find.byType(TextField).last, '报销');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.tap(find.byTooltip('查找引用'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('入账指南'));
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      final review = find.text('核对 1 段引用');
      await tester.tap(review);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      for (final value in [
        'https://example.invalid/v1/chat/completions',
        '什么时候报销？',
        'S1 · 入账指南',
        '个人报销请在周五提交。',
      ]) {
        expect(
          find.descendant(of: dialog, matching: find.text(value)),
          findsOneWidget,
        );
      }
      expect(requests, isEmpty);
      await tester.tap(find.text('返回修改'));
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      await tester.tap(review);
      await tester.pumpAndSettle();
      await tester.tap(find.text('授权发送'));
      for (var i = 0; i < 30 && requests.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 30));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      await tester.pumpAndSettle();
      expect(requests.single, contains('个人报销请在周五提交。'));
      expect(requests.single, isNot(contains('fixture-key')));
      await controller.saveDocument(document.id, '个人报销改为周四提交。');
      await tester.pumpAndSettle();
      final citation = find.text('S1 · 入账指南');
      await tester.scrollUntilVisible(
        citation,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(citation);
      await tester.pumpAndSettle();
      expect(find.text('文档版本 v1'), findsOneWidget);
      expect(find.text('个人报销请在周五提交。'), findsOneWidget);
      expect(find.text('个人报销改为周四提交。'), findsNothing);
      await tester.tap(find.byTooltip('关闭弹层'));
      await tester.pumpAndSettle();
      await controller.deleteDocument(document.id);
      await tester.pumpAndSettle();
      await tester.tap(citation);
      await tester.pumpAndSettle();
      expect(find.text('引用的原文已不可用。'), findsOneWidget);
      expect(requests, hasLength(1));
    },
  );

  testWidgets(
    'backup review stays usable at large text and changes data only on confirmation',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final controller = await launch(tester, const Size(320, 560));
      await controller.createDocument(title: '本机原文', markdown: '尚未替换');
      final time = DateTime.utc(2026, 3, 1);
      final archived = MarkdownDocument(
        id: 'from-backup',
        title: '备份原文',
        markdown: '恢复前的旧版本',
        updatedAt: time,
      ).edit('恢复后的可见版本', at: time.add(const Duration(days: 1)));
      const name = 'perant-workspace-2026-03-01.json';
      final originalSelector = FileSelectorPlatform.instance;
      addTearDown(() => FileSelectorPlatform.instance = originalSelector);
      FileSelectorPlatform.instance = _BackupSelector(
        XFile.fromData(
          backupWorkspace(WorkspaceState(documents: [archived])),
          path: name,
        ),
      );
      await tester.tap(find.byTooltip('文件'));
      await tester.pumpAndSettle();

      Future<void> openReview() async {
        await tester.tap(find.byTooltip('资料工具'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('从备份恢复'));
        for (var i = 0; i < 40 && find.text(name).evaluate().isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 30));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
        }
        await tester.pumpAndSettle();
        expect(find.text(name), findsOneWidget);
        expect(find.text('1 份 · 1 个历史版本'), findsOneWidget);
        expect(find.text('替换并恢复').hitTestable(), findsOneWidget);
        expect(controller.documents.single.title, '本机原文');
      }

      await openReview();
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(
        (await controller.persistence.load()).documents.single.title,
        '本机原文',
      );
      await openReview();
      await tester.tap(find.text('替换并恢复'));
      await tester.pumpAndSettle();
      expect(find.text('工作区已恢复。'), findsOneWidget);
      final restored = (await controller.persistence.load()).documents.single;
      expect(restored.markdown, '恢复后的可见版本');
      expect(restored.history.single.markdown, '恢复前的旧版本');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'model revision requires accepting the selected diff and saving separately',
    (tester) async {
      final controller = await launch(tester, const Size(390, 900));
      final doc = await controller.createDocument(
        title: '校对样本',
        markdown: '开头原文结尾',
      );
      await tester.tap(find.byTooltip('文件'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(doc.title).first);
      await tester.pumpAndSettle();
      final editor = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      for (final accept in [false, true]) {
        editor.selection = const TextSelection(baseOffset: 2, extentOffset: 4);
        await tester.tap(find.byTooltip('文档操作'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('用本地模型润色所选原文'));
        await tester.pumpAndSettle();
        Navigator.of(tester.element(find.text('润色所选原文'))).pop('新文');
        await tester.pumpAndSettle();
        expect(find.text('原文与模型建议'), findsOneWidget);
        await tester.tap(find.text(accept ? '采用到编辑草稿' : '关闭'));
        await tester.pumpAndSettle();
        expect(editor.text, accept ? '开头新文结尾' : '开头原文结尾');
        expect(controller.documents.single.markdown, '开头原文结尾');
      }
      await tester.tap(find.text('保存文档'));
      await tester.pumpAndSettle();
      expect(controller.documents.single.markdown, '开头新文结尾');
      expect(controller.documents.single.history.last.markdown, '开头原文结尾');
    },
  );

  testWidgets('create, edit, confirm and preview an actual document', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final controller = await launch(tester, const Size(320, 640));
    await tester.tap(find.byTooltip('文件'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '工作记录');
    await tester.tap(find.text('创建'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      '# 工作记录\n\n- 确认需求\n- [ ] 下一步\n\n| 项目 | 状态 |\n| --- | --- |\n| 框架 | 完成 |',
    );
    await tester.pump();
    await tester.tap(find.text('保存并确认'));
    await tester.pumpAndSettle();
    expect(controller.documents.single.isConfirmed, isTrue);
    final confirmedSnapshot = await controller.persistence.load();
    expect(confirmedSnapshot.documents.single.isConfirmed, isTrue);
    final confirmedRevision = controller.documents.single.revision;
    await tester.tap(find.text('预览'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('版本已确认'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '导出 PDF'))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '# 工作记录\n\n已更新的会议内容。');
    await tester.pump();
    expect(find.text('有未保存修改'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TextField)).height, greaterThan(100));
    for (final action in [
      find.widgetWithText(OutlinedButton, '保存文档'),
      find.widgetWithText(FilledButton, '保存并确认'),
    ]) {
      expect(tester.getRect(action).bottom, lessThanOrEqualTo(360));
      expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
    }
    await tester.tap(find.text('保存文档'));
    await tester.pumpAndSettle();
    expect(find.text('草稿 · 待确认'), findsOneWidget);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(controller.documents.single.isConfirmed, isFalse);
    expect(
      controller.documents.single.revision,
      greaterThan(confirmedRevision),
    );
    final editedSnapshot = await controller.persistence.load();
    final reopenedDocument = editedSnapshot.documents.single;
    expect(reopenedDocument.isConfirmed, isFalse);
    expect(reopenedDocument.revision, controller.documents.single.revision);
    expect(reopenedDocument.markdown, '# 工作记录\n\n已更新的会议内容。');
    await tester.tap(find.byTooltip('文档操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('版本历史与差异'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('版本 $confirmedRevision'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('将此版本载入草稿'));
    await tester.pumpAndSettle();
    expect(find.text('有未保存修改'), findsOneWidget);
    expect(controller.documents.single.markdown, reopenedDocument.markdown);
    await tester.tap(find.byTooltip('文档操作'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<PopupMenuItem<VoidCallback>>(
            find.widgetWithText(PopupMenuItem<VoidCallback>, '导出 PDF'),
          )
          .enabled,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });
}
