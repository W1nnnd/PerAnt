// SPDX-License-Identifier: GPL-3.0-only
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perant/src/application/workspace_controller.dart';
import 'package:perant/src/data/credential_store.dart';
import 'package:perant/src/data/workspace_state.dart';
import 'package:perant/src/presentation/computer_browser_screen.dart';
import 'package:perant/src/presentation/container_file_editor.dart';
import 'package:perant/src/presentation/theme.dart';
import 'package:perant_platform/perant_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const browser = MethodChannel('dev.perant/browser');
  const runtime = MethodChannel('dev.perant/runtime');
  const savedPath = '/workspace/web-12345678-1234-1234-1234-123456789abc.md';
  final save = find.byKey(const ValueKey('computer-browser-save-page'));
  final savedResult = find.byTooltip('查看保存结果');
  var saves = 0;
  var readBusy = false;
  final reads = <String>[];
  const revised = '另一位编辑者已修订这份摘录。';
  final revisedDigest = 'b' * 64;
  late Map<String, Object?> native;
  setUp(() {
    saves = 0;
    reads.clear();
    readBusy = false;
    native = {
      'id': 'test',
      'url': 'https://example.com/article',
      'title': '测试网页',
      'loading': false,
      'canGoBack': false,
      'canGoForward': false,
      'width': 640,
      'height': 480,
      'visible': false,
      'attached': false,
      'provider': 'test fixture',
      'revision': 1,
    };
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(browser, (call) async {
      final args = Map<String, Object?>.from(call.arguments as Map);
      switch (call.method) {
        case 'open':
          native = {...native, 'id': args['id']};
          return native;
        case 'state':
        case 'visible':
          return native;
        case 'navigate':
          native = {
            ...native,
            'url': args['url'],
            'title': '重新打开的网页',
            'error': '',
            'pageUnavailable': false,
          };
          return native;
        case 'readPage':
          return {
            'id': native['id'],
            'url': native['url'],
            'title': native['title'],
            'revision': native['revision'],
            'text': '正文资料',
            'truncated': true,
          };
        case 'cancel':
        case 'close':
          return null;
        default:
          throw MissingPluginException(call.method);
      }
    });
    messenger.setMockMethodCallHandler(runtime, (call) async {
      if (call.method == 'reserveLinuxTextImport')
        return '12345678-1234-1234-1234-123456789abc';
      if (call.method == 'stopLinuxDesktop') return null;
      if (call.method == 'readLinuxFile') {
        reads.add((call.arguments as Map)['path'] as String);
        if (readBusy) throw PlatformException(code: 'busy', message: '请先结束终端。');
        return {
          'path': savedPath,
          'content': revised,
          'sizeBytes': utf8.encode(revised).length,
          'sha256': revisedDigest,
        };
      }
      if (call.method != 'importLinuxTextFile')
        throw MissingPluginException(call.method);
      saves++;
      final content = (call.arguments as Map)['content'] as String;
      return {
        'path': savedPath,
        'sha256': List.filled(64, 'a').join(),
        'sizeBytes': utf8.encode(content).length,
      };
    });
  });
  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(browser, null);
    messenger.setMockMethodCallHandler(runtime, null);
  });
  testWidgets(
    'only a failed navigation without a document hides the old page',
    (tester) async {
      final controller = WorkspaceController(
        persistence: MemoryWorkspacePersistence(),
        credentials: MemoryCredentialStore(),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: perantTheme(),
          home: ComputerBrowserScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('测试网页'), findsOneWidget);

      native['url'] = 'https://unavailable.invalid/';
      native['error'] = '网页证书验证失败，已停止加载。';
      native['pageUnavailable'] = true;
      await controller.browser.refreshState();
      await tester.pump();
      expect(find.text('测试网页'), findsNothing);
      expect(find.text('网页证书验证失败，已停止加载。'), findsOneWidget);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'https://draft.invalid/');
      await tester.tap(find.text('重试'));
      await tester.pumpAndSettle();
      expect(native['url'], 'https://unavailable.invalid/');
      expect(find.text('重新打开的网页'), findsOneWidget);
      expect(find.text('重试'), findsNothing);

      native['pageUnavailable'] = false;
      native['error'] = '网页服务器返回错误（HTTP 404）。';
      native['title'] = '服务端错误页';
      await controller.browser.refreshState();
      await tester.pump();
      expect(find.text('服务端错误页'), findsOneWidget);
      expect(find.text('网页服务器返回错误（HTTP 404）。'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
  testWidgets(
    'return to desktop hands back the exact published file without saving twice',
    (tester) async {
      final controller = WorkspaceController(
        persistence: MemoryWorkspacePersistence(),
        credentials: MemoryCredentialStore(),
      );
      LinuxFileImport? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: perantTheme(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<LinuxFileImport>(
                  MaterialPageRoute(
                    builder: (_) => ComputerBrowserScreen(
                      controller: controller,
                      returnToDesktop: true,
                    ),
                  ),
                );
              },
              child: const Text('打开测试浏览器'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('打开测试浏览器'));
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      await tester.tap(find.text('返回桌面并定位'));
      await tester.pumpAndSettle();
      expect(result?.path, savedPath);
      expect(controller.browser.lastSavedFile, same(result));
      expect(saves, 1);
      controller.dispose();
    },
  );
  testWidgets(
    'retry opening a saved excerpt reads its current revision once available',
    (tester) async {
      final controller = WorkspaceController(
        persistence: MemoryWorkspacePersistence(),
        credentials: MemoryCredentialStore(),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: perantTheme(),
          home: ComputerBrowserScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      readBusy = true;
      await tester.tap(find.text('打开工作文件'));
      await tester.pumpAndSettle();
      expect(find.text('请先结束终端。'), findsOneWidget);
      expect(controller.manualTerminalActive, isFalse);
      readBusy = false;
      await tester.tap(savedResult);
      await tester.pumpAndSettle();
      await tester.tap(find.text('打开工作文件'));
      await tester.pumpAndSettle();
      final editor = tester.widget<ContainerFileEditor>(
        find.byType(ContainerFileEditor),
      );
      expect(editor.file!.content, revised);
      expect(editor.file!.sha256, revisedDigest);
      expect(reads, [savedPath, savedPath]);
      expect(saves, 1);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );
  for (final width in [320.0, 390.0, 1024.0]) {
    testWidgets('browser controls and save receipt fit width $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final controller = WorkspaceController(
        persistence: MemoryWorkspacePersistence(),
        credentials: MemoryCredentialStore(),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: perantTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: ComputerBrowserScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      final address = find.byKey(const ValueKey('computer-browser-address'));
      expect(tester.getSize(address).width, width - 24);
      expect(tester.getSize(save).height, greaterThanOrEqualTo(48));
      expect(tester.getTopLeft(save).dy, greaterThan(540));
      expect(find.text('保存网页文字'), findsOneWidget);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(saves, 1);
      expect(find.text('已保存网页文字'), findsOneWidget);
      expect(find.text(savedPath), findsOneWidget);
      expect(find.text('正文已截断，请回到网页核对剩余内容。'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      expect(tester.getSize(savedResult).height, greaterThanOrEqualTo(48));
      expect(tester.getBottomRight(savedResult).dx, lessThanOrEqualTo(width));
      controller.browser.takeModelControl();
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      await tester.pump();
    });
  }
  testWidgets('entering the address bar selects the current address', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final controller = WorkspaceController(
      persistence: MemoryWorkspacePersistence(),
      credentials: MemoryCredentialStore(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: perantTheme(),
        home: ComputerBrowserScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    final field = find.byKey(const ValueKey('computer-browser-address'));
    final address = tester.widget<TextField>(field).controller!;
    expect(address.text, isNotEmpty);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(address.selection.start, 0);
    expect(address.selection.end, address.text.length);
    // A second tap while editing places the caret instead of reselecting.
    await tester.tapAt(tester.getTopLeft(field) + const Offset(14, 14));
    await tester.pumpAndSettle();
    expect(address.selection.isCollapsed, isTrue);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    await tester.pump();
  });
}
