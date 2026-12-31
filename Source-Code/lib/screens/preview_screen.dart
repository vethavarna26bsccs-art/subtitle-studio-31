import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/subtitle_project.dart';

class PreviewScreen extends StatefulWidget {
  final SubtitleProject? project;
  final ValueChanged<SubtitleProject> onUpdateProject;

  const PreviewScreen({
    super.key,
    required this.project,
    required this.onUpdateProject,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  Timer? _timer;
  int _positionMs = 1000;
  bool _isPlaying = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlayback(int durationMs) {
    if (_isPlaying) {
      _timer?.cancel();
      setState(() => _isPlaying = false);
      return;
    }
    setState(() => _isPlaying = true);
    _timer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _positionMs += 200;
        if (_positionMs >= durationMs) {
          _positionMs = 0;
          _isPlaying = false;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    if (project == null) {
      return const SafeArea(
        child: Center(child: Text('Select a project to preview subtitles.')),
      );
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final durationMs = project.durationMs < 5000 ? 5000 : project.durationMs;
    final clampedPos = _positionMs.clamp(0, durationMs);
    final currentCue = project.cues
        .where((c) => clampedPos >= c.startMs && clampedPos <= c.endMs)
        .firstOrNull;

    final alignment = switch (project.position) {
      SubtitlePosition.top => Alignment.topCenter,
      SubtitlePosition.middle => Alignment.center,
      SubtitlePosition.bottom => Alignment.bottomCenter,
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preview & Style',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              project.title,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            // Simulated 16:9 cinema player
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF141526), Color(0xFF2E2A5D), Color(0xFF18192E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(16),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${formatCompactTime(clampedPos)} / ${formatCompactTime(durationMs)}',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    Align(
                      alignment: alignment,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: currentCue == null
                            ? const SizedBox.shrink()
                            : Container(
                                key: ValueKey(currentCue.id),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: project.showBackground
                                    ? BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.68),
                                        borderRadius: BorderRadius.circular(12),
                                      )
                                    : null,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      currentCue.text,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: project.fontSize,
                                        fontWeight: FontWeight.w700,
                                        height: 1.25,
                                      ),
                                    ),
                                    if (project.showDualSubtitles &&
                                        currentCue.translation.trim().isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        currentCue.translation,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: const Color(0xFFFFD166),
                                          fontSize: (project.fontSize - 3).clamp(11, 26),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton.filled(
                  onPressed: () => _togglePlayback(durationMs),
                  icon: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                ),
                Expanded(
                  child: Slider(
                    value: clampedPos.toDouble(),
                    min: 0,
                    max: durationMs.toDouble(),
                    onChanged: (value) => setState(() => _positionMs = value.round()),
                  ),
                ),
                Text(
                  formatCompactTime(clampedPos),
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subtitle Style',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    Text('Font Size: ${project.fontSize.round()} pt', style: theme.textTheme.labelLarge),
                    Slider(
                      value: project.fontSize,
                      min: 14,
                      max: 24,
                      divisions: 10,
                      onChanged: (value) => widget.onUpdateProject(
                        project.copyWith(fontSize: value, updatedAt: DateTime.now()),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Position on Screen', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SegmentedButton<SubtitlePosition>(
                      segments: const [
                        ButtonSegment(value: SubtitlePosition.top, label: Text('Top')),
                        ButtonSegment(value: SubtitlePosition.middle, label: Text('Middle')),
                        ButtonSegment(value: SubtitlePosition.bottom, label: Text('Bottom')),
                      ],
                      selected: {project.position},
                      onSelectionChanged: (selected) {
                        widget.onUpdateProject(
                          project.copyWith(position: selected.first, updatedAt: DateTime.now()),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Dark Background Box'),
                      subtitle: const Text('Improves readability over bright video scenes'),
                      value: project.showBackground,
                      onChanged: (value) => widget.onUpdateProject(
                        project.copyWith(showBackground: value, updatedAt: DateTime.now()),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Dual Subtitles'),
                      subtitle: const Text('Show secondary translation line under regional text'),
                      value: project.showDualSubtitles,
                      onChanged: (value) => widget.onUpdateProject(
                        project.copyWith(showDualSubtitles: value, updatedAt: DateTime.now()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
