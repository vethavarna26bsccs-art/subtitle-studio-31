import 'package:material_ui/material_ui.dart';

import '../models/subtitle_project.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Text(
            'Beginner Guide',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            'Everything you need to create clean regional subtitles',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          const _StepCard(
            step: '1',
            title: 'Create a project',
            description: 'Tap "New Project" on Home, enter your movie or clip title, and pick the regional language.',
            icon: Icons.add_box_outlined,
          ),
          const SizedBox(height: 10),
          const _StepCard(
            step: '2',
            title: 'Add short subtitle lines',
            description: 'Keep each line concise (around 3–5 seconds) so viewers can comfortably read while watching.',
            icon: Icons.edit_note_rounded,
          ),
          const SizedBox(height: 10),
          const _StepCard(
            step: '3',
            title: 'Preview & adjust style',
            description: 'Use the Preview tab to test timing, font size, screen position, and dual subtitles.',
            icon: Icons.play_circle_outline_rounded,
          ),
          const SizedBox(height: 10),
          const _StepCard(
            step: '4',
            title: 'Export as SRT',
            description: 'Open Editor and tap "Export SRT" to copy a standard subtitle file compatible with YouTube, VLC, and editors.',
            icon: Icons.download_rounded,
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Supported Languages',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: supportedLanguages
                        .map((lang) => Chip(label: Text(lang)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded, color: colors.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Quick Readability Tips',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('• Aim for 1–2 lines per subtitle block.'),
                  const SizedBox(height: 4),
                  const Text('• Leave a small 0.5s gap between dialogue cues.'),
                  const SizedBox(height: 4),
                  const Text('• Turn on the dark background box for bright outdoor scenes.'),
                  const SizedBox(height: 4),
                  const Text('• Use Dual Subtitles to reach both regional and global audiences.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String step;
  final String title;
  final String description;
  final IconData icon;

  const _StepCard({
    required this.step,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Text(step, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      Icon(icon, size: 18, color: colors.primary),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(description, style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
