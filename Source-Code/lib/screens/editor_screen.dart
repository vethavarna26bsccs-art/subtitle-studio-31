import 'package:material_ui/material_ui.dart';

import '../models/subtitle_project.dart';

class EditorScreen extends StatefulWidget {
  final SubtitleProject? project;
  final List<SubtitleProject> projects;
  final ValueChanged<String> onSelectProject;
  final ValueChanged<SubtitleProject> onUpdateProject;

  const EditorScreen({
    super.key,
    required this.project,
    required this.projects,
    required this.onSelectProject,
    required this.onUpdateProject,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  String? _selectedCueId;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    if (project == null) {
      return const SafeArea(
        child: Center(child: Text('Select or create a project from Home to start editing.')),
      );
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cues = [...project.cues]..sort((a, b) => a.startMs.compareTo(b.startMs));
    final activeCue = cues.where((c) => c.id == _selectedCueId).firstOrNull ??
        (cues.isNotEmpty ? cues.first : null);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Subtitle Editor',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${project.language}${project.secondaryLanguage.isNotEmpty ? ' · ${project.secondaryLanguage}' : ''} · ${cues.length} lines',
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showSrtExport(context, project),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Export SRT'),
                ),
              ],
            ),
          ),
          if (widget.projects.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: widget.projects.map((p) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(p.title),
                        selected: p.id == project.id,
                        onSelected: (_) {
                          setState(() => _selectedCueId = null);
                          widget.onSelectProject(p.id);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          const SizedBox(height: 10),
          // Live mini cinema preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1B2E), Color(0xFF2D2A5E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(14),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        activeCue == null
                            ? '00:00'
                            : '${formatCompactTime(activeCue.startMs)} → ${formatCompactTime(activeCue.endMs)}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: activeCue == null
                        ? const Text('Tap + Add Line to begin', style: TextStyle(color: Colors.white70))
                        : Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  activeCue.text,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (project.showDualSubtitles && activeCue.translation.trim().isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    activeCue.translation,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFFFFD166), fontSize: 12),
                                  ),
                                ],
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: cues.isEmpty
                ? Center(
                    child: Text(
                      'No subtitle lines yet.\nTap "Add Line" below to create one.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                    itemCount: cues.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final cue = cues[index];
                      final isSelected = activeCue?.id == cue.id;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: isSelected
                              ? BorderSide(color: colors.primary, width: 1.5)
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => setState(() => _selectedCueId = cue.id),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: colors.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '#${index + 1}  ${formatCompactTime(cue.startMs)} - ${formatCompactTime(cue.endMs)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: colors.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Edit subtitle line',
                                      onPressed: () => _showCueEditor(context, project, cue),
                                      icon: const Icon(Icons.edit_outlined, size: 18),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Delete subtitle line',
                                      onPressed: () => _deleteCue(project, cue.id),
                                      icon: Icon(Icons.delete_outline_rounded, size: 18, color: colors.error),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  cue.text,
                                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                if (cue.translation.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    cue.translation,
                                    style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _addCue(project),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Subtitle Line'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addCue(SubtitleProject project) {
    final lastEnd = project.cues.isEmpty
        ? 0
        : project.cues.map((c) => c.endMs).reduce((a, b) => a > b ? a : b);
    final start = lastEnd + 500;
    final end = start + 3500;
    final newCue = SubtitleCue(
      id: 'cue-${DateTime.now().millisecondsSinceEpoch}',
      startMs: start,
      endMs: end,
      text: 'New ${project.language} line',
      translation: project.secondaryLanguage.isNotEmpty ? 'Optional translation' : '',
    );
    final updated = project.copyWith(
      cues: [...project.cues, newCue],
      durationMs: end > project.durationMs ? end + 2000 : project.durationMs,
      updatedAt: DateTime.now(),
    );
    setState(() => _selectedCueId = newCue.id);
    widget.onUpdateProject(updated);
    _showCueEditor(context, updated, newCue);
  }

  void _deleteCue(SubtitleProject project, String cueId) {
    final updated = project.copyWith(
      cues: project.cues.where((c) => c.id != cueId).toList(),
      updatedAt: DateTime.now(),
    );
    widget.onUpdateProject(updated);
  }

  void _showCueEditor(BuildContext context, SubtitleProject project, SubtitleCue cue) {
    final textCtrl = TextEditingController(text: cue.text);
    final transCtrl = TextEditingController(text: cue.translation);
    var startMs = cue.startMs;
    var endMs = cue.endMs;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Edit Subtitle Line',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _TimeAdjuster(
                          label: 'Start',
                          value: formatCompactTime(startMs),
                          onMinus: () => setModalState(() {
                            startMs = (startMs - 500).clamp(0, endMs - 500);
                          }),
                          onPlus: () => setModalState(() {
                            startMs = (startMs + 500).clamp(0, endMs - 500);
                          }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TimeAdjuster(
                          label: 'End',
                          value: formatCompactTime(endMs),
                          onMinus: () => setModalState(() {
                            endMs = (endMs - 500).clamp(startMs + 500, 3600000);
                          }),
                          onPlus: () => setModalState(() {
                            endMs = (endMs + 500).clamp(startMs + 500, 3600000);
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: textCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: '${project.language} Subtitle',
                      hintText: 'Keep it short and easy to read',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: transCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: project.secondaryLanguage.isEmpty
                          ? 'Translation (optional)'
                          : '${project.secondaryLanguage} Translation',
                      hintText: 'Optional second line',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      final updatedCue = cue.copyWith(
                        startMs: startMs,
                        endMs: endMs,
                        text: textCtrl.text.trim().isEmpty ? cue.text : textCtrl.text.trim(),
                        translation: transCtrl.text.trim(),
                      );
                      final updatedCues = project.cues
                          .map((c) => c.id == cue.id ? updatedCue : c)
                          .toList();
                      final maxEnd = updatedCues.map((c) => c.endMs).reduce((a, b) => a > b ? a : b);
                      widget.onUpdateProject(
                        project.copyWith(
                          cues: updatedCues,
                          durationMs: maxEnd > project.durationMs ? maxEnd + 2000 : project.durationMs,
                          updatedAt: DateTime.now(),
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Line'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSrtExport(BuildContext context, SubtitleProject project) {
    final srt = project.toSrt();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SRT Export Preview',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                '${project.videoName.replaceAll('.mp4', '')}.srt · ${project.cues.length} subtitle blocks',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 280),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    srt.isEmpty ? 'No subtitles to export yet.' : srt,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Done'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TimeAdjuster extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _TimeAdjuster({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onMinus,
            icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
          ),
          Column(
            children: [
              Text(label, style: theme.textTheme.labelSmall),
              Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onPlus,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
