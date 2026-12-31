import 'package:material_ui/material_ui.dart';

import '../models/subtitle_project.dart';

class HomeScreen extends StatefulWidget {
  final List<SubtitleProject> projects;
  final String? selectedProjectId;
  final ValueChanged<SubtitleProject> onOpenProject;
  final ValueChanged<SubtitleProject> onCreateProject;
  final ValueChanged<String> onDeleteProject;
  final VoidCallback onToggleTheme;
  final bool isDark;

  const HomeScreen({
    super.key,
    required this.projects,
    required this.selectedProjectId,
    required this.onOpenProject,
    required this.onCreateProject,
    required this.onDeleteProject,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedLanguage = 'All';
  String _searchQuery = '';
  String? _uploadedVideoName;
  String _uploadStatus = 'Ready';
  double _uploadProgress = 1.0;

  void _showUploadSheet(BuildContext context) {
    final nameCtrl = TextEditingController(text: 'regional_movie_clip.mp4');
    var selectedLang = 'Tamil';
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
                    'Upload Movie or Video',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select a video file to prepare it for subtitling.',
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                          color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Video File Name',
                      hintText: 'e.g., village_story.mp4',
                      prefixIcon: Icon(Icons.video_file_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedLang,
                    decoration: const InputDecoration(
                      labelText: 'Video Language',
                      prefixIcon: Icon(Icons.translate_rounded),
                    ),
                    items: supportedLanguages
                        .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedLang = v);
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      final raw = nameCtrl.text.trim();
                      final fileName = raw.isEmpty ? 'uploaded_video.mp4' : raw;
                      Navigator.pop(ctx);
                      _startSimulatedUpload(fileName, selectedLang);
                    },
                    icon: const Icon(Icons.cloud_upload_rounded),
                    label: const Text('Upload Video'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _startSimulatedUpload(String fileName, String language) async {
    setState(() {
      _uploadedVideoName = fileName;
      _uploadStatus = 'Uploading...';
      _uploadProgress = 0.2;
    });
    for (final step in [0.45, 0.72, 0.92, 1.0]) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (!mounted) return;
      setState(() => _uploadProgress = step);
    }
    if (!mounted) return;
    setState(() => _uploadStatus = 'Ready');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$fileName uploaded ($language) and ready for subtitles!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final languages = <String>{'All', ...widget.projects.map((p) => p.language)}.toList();
    final filtered = widget.projects.where((p) {
      final matchesLang = _selectedLanguage == 'All' || p.language == _selectedLanguage;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.language.toLowerCase().contains(q) ||
          p.videoName.toLowerCase().contains(q);
      return matchesLang && matchesQuery;
    }).toList();

    final totalCues = widget.projects.fold<int>(0, (sum, p) => sum + p.cues.length);
    final uniqueLangs = widget.projects.map((p) => p.language).toSet().length;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.primary, colors.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.subtitles_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subtitle Studio',
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'Regional movies & video subtitles',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: widget.onToggleTheme,
                    tooltip: widget.isDark ? 'Switch to light mode' : 'Switch to dark mode',
                    icon: Icon(widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.primary,
                      colors.primary.withValues(alpha: 0.82),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create clear subtitles in minutes',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Write in Tamil, Hindi, Telugu, Malayalam & more with dual English lines and instant SRT export.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: () => _showCreateDialog(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: colors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          ),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New Project'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () => _showUploadSheet(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                          label: const Text('Upload Video'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(child: _StatCard(label: 'Projects', value: '${widget.projects.length}', icon: Icons.movie_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: 'Subtitles', value: '$totalCues', icon: Icons.closed_caption_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: 'Languages', value: '$uniqueLangs', icon: Icons.translate_rounded)),
                ],
              ),
            ),
          ),
          if (_uploadedVideoName != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
              sliver: SliverToBoxAdapter(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 78,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1D1B38), Color(0xFF4536A6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _uploadedVideoName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    _uploadProgress >= 1.0
                                        ? Icons.check_circle_rounded
                                        : Icons.cloud_upload_rounded,
                                    size: 14,
                                    color: _uploadProgress >= 1.0 ? Colors.green : colors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _uploadProgress >= 1.0
                                        ? _uploadStatus
                                        : '$_uploadStatus ${(_uploadProgress * 100).round()}%',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: _uploadProgress >= 1.0 ? Colors.green : colors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              if (_uploadProgress < 1.0) ...[
                                const SizedBox(height: 6),
                                LinearProgressIndicator(
                                  value: _uploadProgress,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: const InputDecoration(
                      hintText: 'Search movies or languages...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: languages.map((lang) {
                        final selected = _selectedLanguage == lang;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(lang),
                            selected: selected,
                            onSelected: (_) => setState(() => _selectedLanguage = lang),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Your Projects',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverToBoxAdapter(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Icon(Icons.subtitles_off_outlined, size: 44, color: colors.onSurfaceVariant),
                        const SizedBox(height: 10),
                        Text('No projects found', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Tap "New Project" to start your first subtitle track.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final project = filtered[index];
                  final isSelected = project.id == widget.selectedProjectId;
                  return _ProjectCard(
                    project: project,
                    isSelected: isSelected,
                    onOpen: () => widget.onOpenProject(project),
                    onDelete: () => _confirmDelete(context, project),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, SubtitleProject project) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text('Remove "${project.title}" and all ${project.cues.length} subtitle lines?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              widget.onDeleteProject(project.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final videoCtrl = TextEditingController();
    var primaryLang = 'Tamil';
    var secondaryLang = 'English';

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
                    'New Subtitle Project',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Movie or Video Title',
                      hintText: 'e.g., Village Song Clip',
                      prefixIcon: Icon(Icons.movie_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: videoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Video File Name (optional)',
                      hintText: 'e.g., village_song.mp4',
                      prefixIcon: Icon(Icons.videocam_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: primaryLang,
                    decoration: const InputDecoration(
                      labelText: 'Regional Language',
                      prefixIcon: Icon(Icons.language_rounded),
                    ),
                    items: supportedLanguages
                        .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => primaryLang = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: secondaryLang,
                    decoration: const InputDecoration(
                      labelText: 'Secondary Subtitle (optional)',
                      prefixIcon: Icon(Icons.translate_rounded),
                    ),
                    items: ['None', ...supportedLanguages]
                        .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => secondaryLang = v);
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      final title = titleCtrl.text.trim().isEmpty
                          ? 'Untitled $primaryLang Clip'
                          : titleCtrl.text.trim();
                      final rawVideo = videoCtrl.text.trim();
                      final videoName = rawVideo.isEmpty
                          ? '${title.toLowerCase().replaceAll(' ', '_')}.mp4'
                          : rawVideo;
                      final project = SubtitleProject(
                        id: 'proj-${DateTime.now().millisecondsSinceEpoch}',
                        title: title,
                        videoName: videoName,
                        language: primaryLang,
                        secondaryLanguage: secondaryLang == 'None' ? '' : secondaryLang,
                        durationMs: 18000,
                        updatedAt: DateTime.now(),
                        cues: [
                          SubtitleCue(
                            id: 'cue-${DateTime.now().millisecondsSinceEpoch}',
                            startMs: 500,
                            endMs: 4500,
                            text: 'Write your first $primaryLang subtitle line here.',
                            translation: secondaryLang == 'None'
                                ? ''
                                : 'Add $secondaryLang translation (optional).',
                          ),
                        ],
                      );
                      widget.onCreateProject(project);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Create & Open Editor'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: colors.primary),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            Text(label, style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final SubtitleProject project;
  final bool isSelected;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _ProjectCard({
    required this.project,
    required this.isSelected,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isSelected
            ? BorderSide(color: colors.primary, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.movie_creation_outlined, color: colors.onPrimaryContainer),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Tag(text: project.language, color: colors.primary),
                        if (project.secondaryLanguage.isNotEmpty)
                          _Tag(text: '+ ${project.secondaryLanguage}', color: colors.secondary),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${project.cues.length} lines · ${formatCompactTime(project.durationMs)} · ${project.videoName}',
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete project',
                icon: Icon(Icons.delete_outline_rounded, color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;

  const _Tag({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
