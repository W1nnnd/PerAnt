// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perant/src/application/workspace_controller.dart';
import 'package:perant/src/data/credential_store.dart';
import 'package:perant/src/data/workspace_state.dart';
import 'package:perant/src/presentation/provider_settings.dart';
import 'package:perant/src/presentation/theme.dart';
import 'package:perant_core/perant_core.dart';
import 'package:perant_gateway/perant_gateway.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<WorkspaceController> launch(
    WidgetTester tester, {
    String? presetId,
    bool directory = false,
    void Function(http.Request)? onProbe,
  }) async {
    final credentials = MemoryCredentialStore();
    final client = MockClient((request) async {
      if (directory &&
          request.method == 'GET' &&
          request.url.path == '/v1/models') {
        expect(request.headers['Authorization'], 'Bearer new-profile-key');
        return http.Response('{"data":[{"id":"chosen-office-model"}]}', 200);
      }
      if (onProbe != null) {
        onProbe(request);
        return http.Response(
          'data: {"choices":[{"delta":{"content":"OK"}}]}\n\ndata: [DONE]\n\n',
          200,
          headers: {'content-type': 'text/event-stream'},
        );
      }
      throw StateError('Saving settings must not call an API.');
    });
    final controller = WorkspaceController(
      persistence: MemoryWorkspacePersistence(),
      credentials: credentials,
      gateway: OpenAiGateway(client: client),
    );
    addTearDown(controller.dispose);
    addTearDown(client.close);
    final url = Uri.parse('https://example.invalid/custom/v1/');
    await controller.configure(
      ProviderProfile(
        id: 'primary',
        displayName: '自定义服务',
        baseUrl: url,
        protocol: ApiProtocol.chatCompletions,
        modelId: 'custom-model',
        storageKeyRef: 'perant.api.${Uri.encodeComponent(url.toString())}',
        presetId: presetId,
      ),
      'test-only-custom-key',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: perantTheme(),
        home: Scaffold(
          body: ProviderSettings(controller: controller, onEditPersona: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('local model waits for the file check before offering install', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final directory = Completer<String?>();
    messenger.setMockMethodCallHandler(channel, (_) => directory.future);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    const runtime = MethodChannel('dev.perant/runtime');
    messenger.setMockMethodCallHandler(runtime, (call) async {
      expect(call.method, 'getAvailableStorageBytes');
      return 4000000000;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(runtime, null));
    await launch(tester);

    final model = find.text('本地中文模型');
    await tester.ensureVisible(model);
    await tester.tap(model);
    await tester.pumpAndSettle();
    expect(find.text('正在检查模型文件…'), findsOneWidget);
    expect(find.text('下载模型'), findsNothing);

    directory.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('模型尚未安装'), findsOneWidget);
    expect(find.text('模型目录读取失败。'), findsOneWidget);
    expect(find.textContaining('4.00 GB'), findsOneWidget);
    expect(find.text('上下文'), findsNothing);
    for (final label in ['导入文件', '下载模型']) {
      final action = find.text(label);
      expect(action.hitTestable(), findsOneWidget);
      expect(tester.getCenter(action).dy, greaterThan(550));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved custom service reopens as custom and retains its key', (
    tester,
  ) async {
    final controller = await launch(tester);
    final service = find.byType(DropdownButtonFormField<String>);
    expect(
      tester.widget<DropdownButtonFormField<String>>(service).initialValue,
      'custom',
    );
    expect(find.text('自定义兼容服务'), findsOneWidget);
    await tester.ensureVisible(service);
    await tester.tap(service);
    await tester.pumpAndSettle();
    final custom = find.text('自定义兼容服务').last;
    await tester.ensureVisible(custom);
    await tester.tap(custom);
    await tester.pumpAndSettle();
    final url = tester.widget<TextFormField>(
      find.byKey(const ValueKey('provider-base-url')),
    );
    expect(url.controller!.text, controller.profile!.baseUrl.toString());
    await tester.enterText(
      find.byKey(const ValueKey('provider-model')),
      'updated-custom-model',
    );
    await tester.ensureVisible(find.text('保存配置'));
    await tester.tap(find.text('保存配置'));
    await tester.pumpAndSettle();

    expect(controller.profile!.presetId, isNull);
    expect(controller.profile!.displayName, '自定义服务');
    expect(controller.profile!.modelId, 'updated-custom-model');
    expect(controller.hasKey, isTrue);
    expect(
      await controller.credentials.read(controller.profile!.storageKeyRef!),
      'test-only-custom-key',
    );
    expect(find.text('模型配置已保存，连接测试会单独发起请求。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removed preset falls back to custom without breaking the form', (
    tester,
  ) async {
    await launch(tester, presetId: 'no-longer-in-the-catalog');

    final service = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(service.initialValue, 'custom');
    expect(find.text('自定义兼容服务'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('first-time listing and profile switching keep distinct keys', (
    tester,
  ) async {
    final c = await launch(tester, directory: true);
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final profiles = find.byTooltip('选择已保存的配置');
    await tap(profiles);
    await tap(find.text('新增配置').last);
    await tester.enterText(
      find.byKey(const ValueKey('provider-key')),
      'new-profile-key',
    );
    await tap(find.text('获取模型列表'));
    await tap(find.text('chosen-office-model'));
    await tap(find.text('保存并启用'));
    expect(c.profile!.modelId, 'chosen-office-model');
    expect(c.state.savedProfiles.length, 2);
    await tap(profiles);
    await tap(find.text('自定义服务 · custom-model'));
    await tap(find.text('保存并启用'));
    expect(c.profile!.id, 'primary');
    expect(
      await c.credentials.read(c.profile!.storageKeyRef!),
      'test-only-custom-key',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a custom draft exposes its endpoint and tests only the active saved model',
    (tester) async {
      final requests = <http.Request>[];
      final controller = await launch(tester, onProbe: requests.add);
      final menu = find.byTooltip('选择已保存的配置');
      await tester.ensureVisible(menu);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('新增配置').last);
      await tester.pumpAndSettle();

      final service = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(service);
      await tester.tap(service);
      await tester.pumpAndSettle();
      final custom = find.text('自定义兼容服务').last;
      await tester.ensureVisible(custom);
      await tester.tap(custom);
      await tester.pumpAndSettle();
      final endpoint = find.byKey(const ValueKey('provider-base-url'));
      expect(tester.widget<TextFormField>(endpoint).controller!.text, isEmpty);
      expect(find.text('兼容协议'), findsOneWidget);
      final model = find.byKey(const ValueKey('provider-model'));
      await tester.enterText(model, 'not-saved');

      final probe = find.text('测试连接');
      await tester.ensureVisible(probe);
      await tester.tap(probe);
      for (var i = 0; controller.isTesting && i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(controller.isTesting, isFalse);
      await tester.pumpAndSettle();
      expect(requests.single.url.path, '/custom/v1/chat/completions');
      expect(
        requests.single.headers['Authorization'],
        'Bearer test-only-custom-key',
      );
      expect(jsonDecode(requests.single.body)['model'], 'custom-model');
      expect(controller.profile!.modelId, 'custom-model');
      expect(tester.widget<TextFormField>(model).controller!.text, 'not-saved');
      expect(find.text('连接已验证'), findsOneWidget);
      expect(
        find.textContaining('连接正常，已收到模型回复', findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
