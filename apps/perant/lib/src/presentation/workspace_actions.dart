// SPDX-License-Identifier: GPL-3.0-only
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

final workspaceTabStyle = SegmentedButton.styleFrom(
  selectedBackgroundColor: PerantColors.accentDark,
  selectedForegroundColor: Colors.white,
  foregroundColor: PerantColors.muted,
  backgroundColor: PerantColors.surface,
  side: const BorderSide(color: PerantColors.line),
  minimumSize: const Size(0, 46),
  padding: const EdgeInsets.symmetric(horizontal: 14),
);

class WorkspaceActionList extends StatelessWidget {
  const WorkspaceActionList({
    super.key,
    required this.children,
    this.dividerIndent = 68,
  });

  final List<Widget> children;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) => Material(
    color: PerantColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: PerantColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            Divider(
              height: 1,
              indent: dividerIndent,
              endIndent: 16,
              color: PerantColors.line,
            ),
          children[i],
        ],
      ],
    ),
  );
}

class WorkspaceAction extends StatelessWidget {
  const WorkspaceAction({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.tint = PerantColors.soft,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  final Color tint;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    enabled: onTap != null,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    minTileHeight: 64,
    horizontalTitleGap: 14,
    leading: Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: onTap == null ? PerantColors.paper : tint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 21,
        color: onTap == null ? PerantColors.muted : PerantColors.accentDark,
      ),
    ),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    ),
    subtitle: Text(
      detail,
      style: const TextStyle(
        fontSize: 13,
        height: 1.45,
        color: PerantColors.muted,
      ),
    ),
    trailing: onTap == null
        ? null
        : const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: PerantColors.muted,
          ),
  );
}
