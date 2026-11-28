// SPDX-License-Identifier: GPL-3.0-only
import 'package:material_ui/material_ui.dart';

import '../application/workspace_controller.dart';
import 'theme.dart';
import 'workspace_actions.dart';

/// A status and navigation page, never a background desktop viewer.
///
/// The shell owns navigation and workspace guards. Only an explicit view
/// action may mount the desktop screen and attach its framebuffer.
class ComputerWorkspacePage extends StatelessWidget {
  const ComputerWorkspacePage({
    super.key,
    required this.controller,
    required this.onViewDesktop,
    required this.onOpenBrowser,
    required this.onOpenTerminal,
    required this.onOpenFiles,
  });

  final WorkspaceController controller;
  final VoidCallback onViewDesktop;
  final VoidCallback onOpenBrowser;
  final VoidCallback onOpenTerminal;
  final VoidCallback onOpenFiles;

  bool get _terminalBlocked =>
      controller.isSending ||
      controller.isTesting ||
      controller.isConfiguring ||
      controller.manualTerminalActive ||
      controller.desktop.busy ||
      controller.desktop.running ||
      controller.desktop.modelHasControl ||
      controller.browser.modelHasControl;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      controller,
      controller.desktop,
      controller.browser,
    ]),
    builder: (context, _) {
      final desktop = controller.desktop;
      final modelHasControl =
          desktop.modelHasControl || controller.browser.modelHasControl;
      final linux = controller.capabilities?.linux;
      final unavailable = linux?.available == false;
      final status = modelHasControl
          ? '模型正在操作'
          : desktop.busy
          ? '正在准备本地电脑'
          : controller.isContainerTaskRunning
          ? '正在处理电脑任务'
          : controller.manualTerminalActive
          ? '终端正在使用'
          : desktop.running
          ? 'Linux 桌面已启动'
          : desktop.error != null
          ? '桌面连接需要检查'
          : '尚未启动';
      final detail = modelHasControl
          ? '可以查看进度；接管请使用电脑或浏览器中的接管入口。'
          : desktop.busy
          ? '正在准备真实运行环境，请稍候。'
          : controller.isContainerTaskRunning
          ? '任务仍在执行，已完成的操作可在工作文件中查看。'
          : controller.manualTerminalActive
          ? '请先关闭当前终端，再开始其他工作区操作。'
          : desktop.running
          ? '窗口与文件保留在同一个 /workspace 工作区。'
          : desktop.error != null
          ? '上次连接未完成，打开电脑查看原因并重试。'
          : '打开后连接桌面，离开画面时保留正在运行的应用。';
      final terminalDetail = desktop.running
          ? '请在桌面内打开'
          : controller.manualTerminalActive
          ? '终端正在使用'
          : _terminalBlocked
          ? '当前操作结束后使用'
          : '运行 Linux 工具';

      final needsRetry =
          controller.capabilities?.nativeBridgeAvailable == false;
      return SingleChildScrollView(
        key: const ValueKey('computer-workspace-scroll'),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('我们的工作区', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 18),
            if (!unavailable) ...[
              Material(
                color: PerantColors.accentDark,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('computer-workspace-view-desktop'),
                  onTap: onViewDesktop,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.desktop_windows_outlined,
                              color: Colors.white,
                              size: 26,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Linux 桌面',
                                style: TextStyle(
                                  fontSize: 21,
                                  height: 1.3,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          status,
                          key: const ValueKey('computer-workspace-status'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          detail,
                          style: const TextStyle(
                            color: PerantColors.tintStrong,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                '查看电脑',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 10, 4, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: PerantColors.muted,
                    ),
                    SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '模型操作桌面，需要你为本次任务单独授权。',
                        style: TextStyle(
                          color: PerantColors.muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            WorkspaceActionList(
              children: [
                WorkspaceAction(
                  key: const ValueKey('computer-workspace-browser'),
                  icon: Icons.language_rounded,
                  title: '浏览器',
                  detail: controller.browser.modelHasControl
                      ? '模型正在操作'
                      : controller.browser.running
                      ? '继续查看网页'
                      : '阅读与保存网页',
                  onTap: onOpenBrowser,
                ),
                WorkspaceAction(
                  key: const ValueKey('computer-workspace-files'),
                  icon: Icons.folder_outlined,
                  title: '工作文件',
                  detail: '打开网页摘录与任务文件',
                  tint: PerantColors.peach,
                  onTap: onOpenFiles,
                ),
                if (!unavailable)
                  WorkspaceAction(
                    key: const ValueKey('computer-workspace-terminal'),
                    icon: Icons.terminal_rounded,
                    title: '终端',
                    detail: terminalDetail,
                    onTap: _terminalBlocked ? null : onOpenTerminal,
                  ),
              ],
            ),
            if (unavailable)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 22, 4, 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: PerantColors.muted,
                      size: 18,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '当前平台暂不支持 Linux',
                            key: const ValueKey('computer-workspace-status'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            linux!.reason,
                            style: const TextStyle(
                              color: PerantColors.muted,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (needsRetry)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: controller.refreshCapabilities,
                  child: const Text('重新检查设备能力'),
                ),
              ),
          ],
        ),
      );
    },
  );
}
