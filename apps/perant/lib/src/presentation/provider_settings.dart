// SPDX-License-Identifier: GPL-3.0-only
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perant_core/perant_core.dart';

import '../application/workspace_controller.dart';
import 'local_model_screen.dart';
import 'theme.dart';
import 'workspace_actions.dart';

class ProviderSettings extends StatefulWidget {
  const ProviderSettings({
    super.key,
    required this.controller,
    required this.onEditPersona,
  });

  final WorkspaceController controller;
  final VoidCallback onEditPersona;
  @override
  State<ProviderSettings> createState() => _ProviderSettingsState();
}

class _ProviderSettingsState extends State<ProviderSettings> {
  final _form = GlobalKey<FormState>();
  late String _preset;
  late ApiProtocol _protocol;
  late final TextEditingController _url;
  late final TextEditingController _model;
  final _key = TextEditingController();
  final _temperature = TextEditingController();
  final _topP = TextEditingController();
  late String _profileId;
  bool _saving = false;
  bool _showKey = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    final profile = widget.controller.profile;
    _profileId = profile?.id ?? 'primary';
    _temperature.text = profile?.options['temperature']?.toString() ?? '';
    _topP.text = profile?.options['top_p']?.toString() ?? '';
    _preset = profile == null
        ? 'openai'
        : ProviderCatalog.find(profile.presetId ?? '')?.id ?? 'custom';
    _protocol = profile?.protocol ?? ApiProtocol.responses;
    _url = TextEditingController(
      text:
          profile?.baseUrl.toString() ??
          ProviderCatalog.presets.first.baseUrl.toString(),
    );
    _model = TextEditingController(text: profile?.modelId ?? '');
  }

  @override
  void dispose() {
    _url.dispose();
    _model.dispose();
    _key.dispose();
    _temperature.dispose();
    _topP.dispose();
    super.dispose();
  }

  void _select(String value) {
    setState(() {
      _preset = value;
      final preset = ProviderCatalog.find(value);
      _url.text = preset?.baseUrl.toString() ?? '';
      if (preset != null) _protocol = preset.protocol;
      _key.clear();
    });
  }

  ProviderProfile? get _saved => widget.controller.state.savedProfiles
      .where((p) => p.id == _profileId)
      .firstOrNull;

  void _edit(ProviderProfile? p) {
    setState(() {
      _profileId = p?.id ?? 'profile-${DateTime.now().microsecondsSinceEpoch}';
      _preset = p == null
          ? 'openai'
          : ProviderCatalog.find(p.presetId ?? '')?.id ?? 'custom';
      _protocol = p?.protocol ?? ApiProtocol.responses;
      _url.text = (p?.baseUrl ?? ProviderCatalog.presets.first.baseUrl)
          .toString();
      _model.text = p?.modelId ?? '';
      _temperature.text = p?.options['temperature']?.toString() ?? '';
      _topP.text = p?.options['top_p']?.toString() ?? '';
      _key.clear();
      _showKey = false;
      _error = null;
    });
  }

  ProviderProfile _draft({bool forDirectory = false}) {
    final preset = ProviderCatalog.find(_preset);
    final saved = _saved;
    final url = Uri.parse(_url.text.trim());
    final options = {...?saved?.options}
      ..remove('temperature')
      ..remove('top_p');
    if (!forDirectory) {
      if (_temperature.text.trim().isNotEmpty)
        options['temperature'] = double.parse(_temperature.text.trim());
      if (_topP.text.trim().isNotEmpty)
        options['top_p'] = double.parse(_topP.text.trim());
    }
    return ProviderProfile(
      id: _profileId,
      displayName: preset?.displayName ?? '自定义服务',
      baseUrl: url,
      protocol: _protocol,
      modelId: forDirectory ? 'directory' : _model.text.trim(),
      storageKeyRef: saved?.storageKeyRef ?? 'perant.profile.$_profileId',
      presetId: preset?.id,
      options: options,
      headers: saved?.baseUrl == url && saved?.presetId == preset?.id
          ? saved!.headers
          : const {},
    );
  }

  Future<void> _listModels() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final ids = await widget.controller.availableModels(
        _draft(forDirectory: true),
        _key.text,
      );
      if (!mounted) return;
      if (ids.isEmpty) {
        setState(() => _error = '服务没有列出可用模型，可手动填写模型 ID。');
        return;
      }
      final id = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('选择可用模型'),
          content: SizedBox(
            width: 360,
            height: 320,
            child: ListView.builder(
              itemCount: ids.length,
              itemBuilder: (c, i) => ListTile(
                title: Text(ids[i]),
                onTap: () => Navigator.pop(c, ids[i]),
              ),
            ),
          ),
        ),
      );
      if (mounted && id != null) setState(() => _model.text = id);
    } catch (_) {
      if (mounted)
        setState(() => _error = '无法取得模型列表。请核对当前服务地址与 Key，也可手动填写模型 ID。');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final profile = _draft();
      await widget.controller.configure(profile, _key.text);
      if (!mounted) return;
      _key.clear();
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('模型配置已保存，连接测试会单独发起请求。')));
    } on ArgumentError {
      if (mounted) setState(() => _error = '请填写有效的 HTTPS 地址、模型名和 API Key。');
    } catch (_) {
      if (mounted) setState(() => _error = '无法保存配置，请结束当前请求或检查安全存储。');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _activeConnection(ProviderProfile profile, {required bool busy}) {
    final controller = widget.controller;
    final theme = Theme.of(context).textTheme;
    final testing = controller.isTesting && !_saving;
    final canTest = !busy && controller.canChat;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PerantColors.greenSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('当前使用', style: theme.bodySmall),
            Text(
              profile.modelId,
              style: theme.titleLarge,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${profile.displayName} · ${profile.protocol.label}',
              style: theme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              controller.hasKey ? profile.verification.label : '缺少 API Key',
              style: const TextStyle(
                color: PerantColors.accentDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: canTest ? controller.testConnection : null,
                  icon: const Icon(Icons.network_check_rounded, size: 18),
                  label: Text(testing ? '正在测试…' : '测试连接'),
                ),
                TextButton(
                  onPressed: canTest
                      ? () => controller.testConnection(verifyTool: true)
                      : null,
                  child: const Text('测试工具往返'),
                ),
              ],
            ),
            if (testing) const LinearProgressIndicator(minHeight: 3),
            if (controller.connectionMessage case final result?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: SelectableText(result, style: theme.bodyMedium),
                ),
              ),
            const SizedBox(height: 4),
            Text('测试会向当前模型发送少量请求，可能产生 API 费用。', style: theme.bodySmall),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) => _settings(context),
  );

  Widget _settings(BuildContext context) {
    final controller = widget.controller;
    final profile = controller.profile;
    final saved = _saved;
    final preset = ProviderCatalog.find(_preset);
    final editingActive = profile?.id == _profileId;
    final busy =
        _saving ||
        controller.isTesting ||
        controller.isSending ||
        controller.isConfiguring ||
        controller.manualTerminalActive;
    final endpointFields = <Widget>[
      TextFormField(
        key: const ValueKey('provider-base-url'),
        controller: _url,
        enabled: !busy,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(labelText: 'Base URL'),
        validator: (value) {
          final uri = Uri.tryParse(value?.trim() ?? '');
          if (uri == null ||
              !uri.hasAuthority ||
              uri.userInfo.isNotEmpty ||
              uri.hasQuery ||
              uri.hasFragment ||
              !(uri.scheme == 'https' ||
                  (uri.scheme == 'http' &&
                      [
                        'localhost',
                        '127.0.0.1',
                        '::1',
                        '[::1]',
                      ].contains(uri.host))))
            return '使用不含凭据、查询参数的 HTTPS 地址';
          return null;
        },
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<ApiProtocol>(
        key: ValueKey(_protocol),
        initialValue: _protocol,
        isExpanded: true,
        decoration: const InputDecoration(labelText: '兼容协议'),
        items: ApiProtocol.values
            .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
            .toList(),
        onChanged: busy
            ? null
            : (value) {
                if (value != null) setState(() => _protocol = value);
              },
      ),
      const SizedBox(height: 12),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '连接你的模型',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 12),
                if (profile == null)
                  const Text('选择服务，填写模型 ID 和 API Key。')
                else
                  _activeConnection(profile, busy: busy),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        editingActive
                            ? '编辑当前配置'
                            : saved == null
                            ? '新增配置'
                            : '编辑其他配置',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (profile != null)
                      PopupMenuButton<String>(
                        tooltip: '选择已保存的配置',
                        enabled: !busy,
                        onSelected: (id) => _edit(
                          controller.state.savedProfiles
                              .where((p) => p.id == id)
                              .firstOrNull,
                        ),
                        itemBuilder: (_) => [
                          for (final p in controller.state.savedProfiles)
                            PopupMenuItem(
                              value: p.id,
                              child: Text(
                                '${p.displayName} · ${p.modelId}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          const PopupMenuItem(value: '', child: Text('新增配置')),
                        ],
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 14,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '配置列表',
                                style: TextStyle(
                                  color: PerantColors.accentDark,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.expand_more_rounded,
                                size: 18,
                                color: PerantColors.accent,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('preset-$_profileId'),
                  initialValue: _preset,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '模型服务'),
                  items: [
                    ...ProviderCatalog.presets.map(
                      (p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(p.displayName),
                      ),
                    ),
                    const DropdownMenuItem(
                      value: 'custom',
                      child: Text('自定义兼容服务'),
                    ),
                  ],
                  onChanged: busy
                      ? null
                      : (value) {
                          if (value != null && value != _preset) _select(value);
                        },
                ),
                const SizedBox(height: 12),
                if (preset == null) ...endpointFields,
                TextFormField(
                  key: const ValueKey('provider-model'),
                  controller: _model,
                  enabled: !busy,
                  decoration: const InputDecoration(
                    labelText: '模型 ID',
                    hintText: '填写服务商提供的可用模型名',
                  ),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? '请填写模型 ID' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('provider-key'),
                  controller: _key,
                  enabled: !busy,
                  obscureText: !_showKey,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText:
                        saved != null && (!editingActive || controller.hasKey)
                        ? 'API Key（已保存，留空保留）'
                        : 'API Key',
                    suffixIcon: IconButton(
                      tooltip: _showKey ? '隐藏 Key' : '显示 Key',
                      onPressed: () => setState(() => _showKey = !_showKey),
                      icon: Icon(
                        _showKey
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  validator: (value) =>
                      (saved == null ||
                              (editingActive && !controller.hasKey)) &&
                          (value == null || value.trim().isEmpty)
                      ? '请填写 API Key'
                      : null,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: busy ? null : _listModels,
                  icon: const Icon(Icons.list),
                  label: const Text('获取模型列表'),
                ),
                Text(
                  kIsWeb
                      ? '浏览器预览的 Key 仅保留在当前页面内存中，刷新后需重新填写。'
                      : 'Key 保存在系统安全存储中，不进入文档和普通配置数据。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                ExpansionTile(
                  key: ValueKey('advanced-$_profileId'),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 16),
                  title: Text(preset == null ? '生成参数' : '接口地址与高级设置'),
                  children: [
                    const SizedBox(height: 8),
                    if (preset != null) ...endpointFields,
                    TextFormField(
                      controller: _temperature,
                      enabled: !busy,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Temperature（可选，0–2）',
                      ),
                      validator: (s) {
                        if (s == null || s.trim().isEmpty) return null;
                        final n = double.tryParse(s.trim());
                        return n != null && n.isFinite && n >= 0 && n <= 2
                            ? null
                            : '请输入 0 到 2 的数';
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _topP,
                      enabled: !busy,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Top P（可选，大于 0 且不超过 1）',
                      ),
                      validator: (s) {
                        if (s == null || s.trim().isEmpty) return null;
                        final n = double.tryParse(s.trim());
                        return n != null && n.isFinite && n > 0 && n <= 1
                            ? null
                            : '请输入大于 0 且不超过 1 的数';
                      },
                    ),
                  ],
                ),
                if (preset != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      preset.configurationNote,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton.icon(
                  onPressed: busy ? null : _save,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(
                    _saving
                        ? '正在处理…'
                        : editingActive
                        ? '保存配置'
                        : '保存并启用',
                  ),
                ),
                const SizedBox(height: 24),
                Text('此设备', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                WorkspaceActionList(
                  children: [
                    WorkspaceAction(
                      icon: Icons.memory_outlined,
                      title: '本地中文模型',
                      detail: '离线提问、查资料和创建笔记',
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) =>
                              LocalModelScreen(controller: controller),
                        ),
                      ),
                    ),
                    WorkspaceAction(
                      icon: Icons.face_outlined,
                      title: '称呼与界面偏好',
                      detail:
                          '${controller.state.companionName} · ${controller.state.companionTone}',
                      onTap: widget.onEditPersona,
                      tint: PerantColors.peach,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Detail('资料存储', controller.persistence.description),
                _Detail(
                  'Linux 环境',
                  controller.capabilities?.linux.available == true
                      ? '已连接'
                      : '尚未接入',
                ),
                _Detail(
                  '后台执行',
                  controller.capabilities?.backgroundTasks.available == true
                      ? '已连接'
                      : '尚未接入',
                ),
                const _Detail('代码许可', 'GPLv3 · GPL-3.0-only'),
                const SizedBox(height: 16),
                TextButton(
                  onPressed:
                      busy ||
                          !controller.hasKey ||
                          controller.profile?.id != _profileId
                      ? null
                      : () async {
                          final approved = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('删除已保存的 API Key？'),
                              content: const Text('文档和任务记录会保留，需要时可重新填写 Key。'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(c, false),
                                  child: const Text('保留'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(c, true),
                                  child: const Text('删除 Key'),
                                ),
                              ],
                            ),
                          );
                          if (approved == true)
                            await controller.removeCredential();
                        },
                  child: const Text('删除已保存的 Key'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: const TextStyle(color: PerantColors.muted)),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
