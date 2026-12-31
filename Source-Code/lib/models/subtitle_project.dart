enum SubtitlePosition { bottom, middle, top }

class SubtitleCue {
  final String id;
  final int startMs;
  final int endMs;
  final String text;
  final String translation;

  const SubtitleCue({
    required this.id,
    required this.startMs,
    required this.endMs,
    required this.text,
    this.translation = '',
  });

  SubtitleCue copyWith({
    String? id,
    int? startMs,
    int? endMs,
    String? text,
    String? translation,
  }) {
    return SubtitleCue(
      id: id ?? this.id,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      text: text ?? this.text,
      translation: translation ?? this.translation,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'startMs': startMs,
        'endMs': endMs,
        'text': text,
        'translation': translation,
      };

  factory SubtitleCue.fromJson(Map<String, dynamic> json) => SubtitleCue(
        id: json['id'] as String,
        startMs: json['startMs'] as int,
        endMs: json['endMs'] as int,
        text: json['text'] as String,
        translation: (json['translation'] as String?) ?? '',
      );
}

class SubtitleProject {
  final String id;
  final String title;
  final String videoName;
  final String language;
  final String secondaryLanguage;
  final int durationMs;
  final DateTime updatedAt;
  final List<SubtitleCue> cues;
  final double fontSize;
  final SubtitlePosition position;
  final bool showBackground;
  final bool showDualSubtitles;

  const SubtitleProject({
    required this.id,
    required this.title,
    required this.videoName,
    required this.language,
    this.secondaryLanguage = 'English',
    this.durationMs = 60000,
    required this.updatedAt,
    required this.cues,
    this.fontSize = 18,
    this.position = SubtitlePosition.bottom,
    this.showBackground = true,
    this.showDualSubtitles = true,
  });

  SubtitleProject copyWith({
    String? id,
    String? title,
    String? videoName,
    String? language,
    String? secondaryLanguage,
    int? durationMs,
    DateTime? updatedAt,
    List<SubtitleCue>? cues,
    double? fontSize,
    SubtitlePosition? position,
    bool? showBackground,
    bool? showDualSubtitles,
  }) {
    return SubtitleProject(
      id: id ?? this.id,
      title: title ?? this.title,
      videoName: videoName ?? this.videoName,
      language: language ?? this.language,
      secondaryLanguage: secondaryLanguage ?? this.secondaryLanguage,
      durationMs: durationMs ?? this.durationMs,
      updatedAt: updatedAt ?? this.updatedAt,
      cues: cues ?? this.cues,
      fontSize: fontSize ?? this.fontSize,
      position: position ?? this.position,
      showBackground: showBackground ?? this.showBackground,
      showDualSubtitles: showDualSubtitles ?? this.showDualSubtitles,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'videoName': videoName,
        'language': language,
        'secondaryLanguage': secondaryLanguage,
        'durationMs': durationMs,
        'updatedAt': updatedAt.toIso8601String(),
        'cues': cues.map((c) => c.toJson()).toList(),
        'fontSize': fontSize,
        'position': position.name,
        'showBackground': showBackground,
        'showDualSubtitles': showDualSubtitles,
      };

  factory SubtitleProject.fromJson(Map<String, dynamic> json) {
    final posName = (json['position'] as String?) ?? 'bottom';
    final position = SubtitlePosition.values.firstWhere(
      (e) => e.name == posName,
      orElse: () => SubtitlePosition.bottom,
    );
    return SubtitleProject(
      id: json['id'] as String,
      title: json['title'] as String,
      videoName: json['videoName'] as String,
      language: json['language'] as String,
      secondaryLanguage: (json['secondaryLanguage'] as String?) ?? '',
      durationMs: (json['durationMs'] as int?) ?? 60000,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ?? DateTime.now(),
      cues: ((json['cues'] as List<dynamic>?) ?? [])
          .map((e) => SubtitleCue.fromJson(e as Map<String, dynamic>))
          .toList(),
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18,
      position: position,
      showBackground: (json['showBackground'] as bool?) ?? true,
      showDualSubtitles: (json['showDualSubtitles'] as bool?) ?? true,
    );
  }

  String toSrt() {
    final sorted = [...cues]..sort((a, b) => a.startMs.compareTo(b.startMs));
    final buffer = StringBuffer();
    for (var i = 0; i < sorted.length; i++) {
      final cue = sorted[i];
      buffer.writeln('${i + 1}');
      buffer.writeln('${formatSrtTime(cue.startMs)} --> ${formatSrtTime(cue.endMs)}');
      buffer.writeln(cue.text.trim());
      if (showDualSubtitles && cue.translation.trim().isNotEmpty) {
        buffer.writeln(cue.translation.trim());
      }
      buffer.writeln();
    }
    return buffer.toString().trimRight();
  }
}

const List<String> supportedLanguages = [
  'Tamil',
  'Telugu',
  'Malayalam',
  'Hindi',
  'Kannada',
  'English',
];

String formatCompactTime(int ms) {
  final totalSeconds = (ms / 1000).floor().clamp(0, 359999);
  final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String formatSrtTime(int ms) {
  final clamped = ms < 0 ? 0 : ms;
  final hours = (clamped ~/ 3600000).toString().padLeft(2, '0');
  final minutes = ((clamped % 3600000) ~/ 60000).toString().padLeft(2, '0');
  final seconds = ((clamped % 60000) ~/ 1000).toString().padLeft(2, '0');
  final millis = (clamped % 1000).toString().padLeft(3, '0');
  return '$hours:$minutes:$seconds,$millis';
}
