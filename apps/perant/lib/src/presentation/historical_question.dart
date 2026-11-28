// SPDX-License-Identifier: MIT
import 'package:material_ui/material_ui.dart';
import 'package:perant_core/perant_core.dart';

import '../data/library_search.dart';
import '../data/semantic_index.dart';
import '../application/historical_excerpt.dart';
import '../application/workspace_controller.dart';
import 'theme.dart';

typedef HistoricalQuestion = ({
  String prompt,
  List<HistoricalExcerpt> excerpts,
});

class HistoricalQuestionPage extends StatefulWidget {
  const HistoricalQuestionPage({
    super.key,
    required this.controller,
    required this.profile,
    this.initial = '',
  });
  final WorkspaceController controller;
  final ProviderProfile profile;
  final String initial;
  @override
  State<HistoricalQuestionPage> createState() => _HistoricalQuestionPageState();
}

class _HistoricalQuestionPageState extends State<HistoricalQuestionPage> {
  late final prompt = TextEditingController(text: widget.initial);
  final term = TextEditingController();
  final selected = <(SourceVersion, int), HistoricalExcerpt>{};
  List<HistoricalExcerpt> available = [];
  bool searching = false;
  String? info;
  @override
  void dispose() {
    prompt.dispose();
    term.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = term.text.trim();
    if (q.isEmpty || q.runes.length > 128 || searching) return;
    setState(() {
      searching = true;
      info = null;
    });
    try {
      final c = widget.controller, store = c.persistence;
      final list = store is SemanticControl
          ? await (store as SemanticControl).hybridSearch(q)
          : store is PassageSearch
          ? await (store as PassageSearch).searchPassages(q)
          : LibrarySearch.inMemory(c.documents, q);
      if (!mounted) return;
      final docs = {for (final d in c.documents) d.id: d};
      final items = <HistoricalExcerpt>[];
      for (final h in list) {
        final doc = docs[h.documentId];
        if (doc == null) continue;
        final excerpt = await HistoricalExcerpt.readPassage(doc, h, store);
        if (!mounted) return;
        if (excerpt != null) items.add(excerpt);
      }
      items.addAll(
        c.state.memories.records.values
            .where((m) => m.text.toLowerCase().contains(q.toLowerCase()))
            .take(10)
            .map(HistoricalExcerpt.memory),
      );
      setState(() {
        available = items;
        if (items.isEmpty) info = '没有找到相符的资料或记忆。';
      });
    } catch (_) {
      if (mounted) setState(() => info = '暂时无法检索，请重试。');
    } finally {
      if (mounted) setState(() => searching = false);
    }
  }

  Future<void> _review() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final request = (
      prompt: prompt.text.trim(),
      excerpts: selected.values.toList(),
    );
    final profile = widget.profile;
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('核对并发送'),
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        titlePadding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        contentPadding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
        actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${profile.displayName} · ${profile.modelId}'),
            const SizedBox(height: 6),
            SelectableText(profile.apiEndpoint.toString()),
            const Divider(height: 26),
            Text(request.prompt),
            for (final (index, excerpt) in request.excerpts.indexed) ...[
              const SizedBox(height: 14),
              Text(
                'S${index + 1} · ${excerpt.payloadTitle}',
                style: Theme.of(dialogContext).textTheme.titleMedium,
              ),
              SelectableText(excerpt.text),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('返回修改'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('授权发送'),
          ),
        ],
      ),
    );
    if (mounted && approved == true) Navigator.pop(context, request);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('引用本机资料提问')),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _picker()),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: FilledButton.icon(
              onPressed:
                  selected.isEmpty || prompt.text.trim().isEmpty || searching
                  ? null
                  : _review,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                selected.isEmpty ? '核对引用' : '核对 ${selected.length} 段引用',
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _picker() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      TextFormField(
        controller: prompt,
        minLines: 2,
        maxLines: 4,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(labelText: '本轮问题'),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: term,
        maxLength: 128,
        onSubmitted: (_) => _search(),
        decoration: InputDecoration(
          labelText: '查找资料或记忆',
          suffixIcon: IconButton(
            onPressed: searching ? null : _search,
            icon: const Icon(Icons.search),
            tooltip: '查找引用',
          ),
        ),
      ),
      if (searching) const LinearProgressIndicator(),
      if (info != null) Text(info!),
      if (selected.isNotEmpty)
        Wrap(
          spacing: 8,
          children: [
            for (final (index, e) in selected.values.indexed)
              InputChip(
                backgroundColor: PerantColors.soft,
                label: Text(
                  'S${index + 1} · ${e.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                deleteButtonTooltipMessage: '移除引用',
                onDeleted: () =>
                    setState(() => selected.remove((e.source, e.offset))),
              ),
          ],
        ),
      for (final e in available)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(e.title),
          subtitle: Text(e.text, maxLines: 3, overflow: TextOverflow.ellipsis),
          value: selected.containsKey((e.source, e.offset)),
          onChanged: (checked) {
            setState(() {
              final k = (e.source, e.offset);
              if (checked != true) {
                selected.remove(k);
              } else if (selected.length < 5) {
                selected[k] = e;
              } else {
                info = '每轮最多选 5 个片段。';
              }
            });
          },
        ),
    ],
  );
}
