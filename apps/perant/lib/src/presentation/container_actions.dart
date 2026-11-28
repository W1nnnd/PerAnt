// SPDX-License-Identifier: GPL-3.0-only
import 'package:material_ui/material_ui.dart';
import 'package:perant_core/perant_core.dart';
import 'package:perant_platform/perant_platform.dart';

import '../application/workspace_controller.dart';
import '../data/workspace_state.dart';
import 'container_file_editor.dart';
import 'theme.dart';

String containerActionStatusLabel(ContainerActionStatus status) =>
    switch (status) {
      ContainerActionStatus.queued => '等待执行',
      ContainerActionStatus.running => '正在执行',
      ContainerActionStatus.awaitingApproval => '等待你的确认',
      ContainerActionStatus.succeeded => '已完成',
      ContainerActionStatus.failed => '执行失败',
      ContainerActionStatus.denied => '已拒绝',
      ContainerActionStatus.interrupted => '已中断',
      ContainerActionStatus.cancelled => '已取消',
    };

typedef RecordedPage = ({WorkspaceWrite file, String? title});

Future<void> openRecordedPage(
  BuildContext context,
  WorkspaceController controller,
  RecordedPage page, {
  bool preview = false,
}) => _showWorkspaceEditor(
  context,
  () => ContainerFileEditor.openExisting(
    controller,
    page.file.path,
    expectedSha256: page.file.sha256,
    initialPreview: preview,
    title: preview ? page.title : null,
  ),
);

Future<void> _showWorkspaceEditor(
  BuildContext context,
  Future<ContainerFileEditor> Function() load,
) async {
  try {
    final editor = await load();
    if (!context.mounted) return;
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => editor));
  } catch (error) {
    if (!context.mounted) return;
    final message = switch (error) {
      RuntimeBridgeException(:final message) => message,
      StateError(:final message) => message.toString(),
      _ => '暂时无法打开工作文件，请稍后重试。',
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class ContainerActions extends StatelessWidget {
  const ContainerActions({
    super.key,
    required this.actions,
    required this.controller,
  });
  final List<ContainerAction> actions;
  final WorkspaceController controller;

  Future<void> _checkWrite(BuildContext context, ContainerAction action) =>
      _showWorkspaceEditor(context, () async {
        final file = await controller.checkWorkspaceWrite(action.id);
        return ContainerFileEditor(
          controller: controller,
          path: file.path,
          file: file,
          writeMatchedAtOpen: file.sha256 == action.expectedWrite!.sha256,
        );
      });

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            '模型的文件操作和命令会记录在这里。\n返回对话，开启容器协作后发送任务。',
            textAlign: TextAlign.center,
            style: TextStyle(color: PerantColors.muted, height: 1.7),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: actions.length,
      separatorBuilder: (_, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final action = actions[index];
        final page = action.savedBrowserPage;
        final checked =
            action.canCheckWrite &&
            controller.state.tasks.any(
              (t) =>
                  t.id == action.taskId &&
                  t.steps.any(
                    (s) =>
                        s.id == action.id &&
                        s.status == TaskStepStatus.succeeded,
                  ),
            );
        final working =
            action.status == ContainerActionStatus.running ||
            action.status == ContainerActionStatus.awaitingApproval;
        return ExpansionTile(
          key: ValueKey(action.id),
          initiallyExpanded: action.canCheckWrite && !checked,
          tilePadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
          leading: Icon(
            action.tool == 'container_run_command'
                ? Icons.terminal_rounded
                : Icons.insert_drive_file_outlined,
          ),
          title: Text(
            page?.title ?? action.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${containerActionStatusLabel(action.status)}${checked ? ' · 曾核对内容一致' : ''}${action.exitCode == null ? '' : ' · 退出码 ${action.exitCode}'}',
                style: TextStyle(
                  color: working ? PerantColors.ink : PerantColors.muted,
                  fontWeight: working ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (page != null || action.canCheckWrite)
                TextButton.icon(
                  onPressed:
                      controller.manualTerminalActive || controller.isSending
                      ? null
                      : page == null
                      ? () => _checkWrite(context, action)
                      : () => openRecordedPage(context, controller, page),
                  icon: Icon(
                    page == null
                        ? Icons.find_in_page_outlined
                        : Icons.description_outlined,
                  ),
                  label: Text(page == null ? '核对工作文件' : '打开网页摘录'),
                ),
            ],
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SelectableText(
                action.summary,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            if (action.output?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 280),
                padding: const EdgeInsets.all(12),
                color: PerantColors.soft,
                child: SingleChildScrollView(
                  child: SelectableText(
                    action.output!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
