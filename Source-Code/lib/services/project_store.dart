import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/subtitle_project.dart';

class ProjectStore {
  static const _storageKey = 'subtitle_studio_projects_v1';

  Future<List<SubtitleProject>> loadProjects() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        final samples = sampleProjects();
        await saveProjects(samples);
        return samples;
      }
      final list = jsonDecode(raw) as List<dynamic>;
      final projects = list
          .map((e) => SubtitleProject.fromJson(e as Map<String, dynamic>))
          .toList();
      if (projects.isEmpty) {
        return sampleProjects();
      }
      return projects;
    } catch (_) {
      return sampleProjects();
    }
  }

  Future<void> saveProjects(List<SubtitleProject> projects) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(projects.map((p) => p.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {
      // Ignore storage errors gracefully in preview/test environments.
    }
  }

  static List<SubtitleProject> sampleProjects() {
    final now = DateTime.now();
    return [
      SubtitleProject(
        id: 'proj-monsoon',
        title: 'Monsoon Memories',
        videoName: 'monsoon_memories_clip.mp4',
        language: 'Tamil',
        secondaryLanguage: 'English',
        durationMs: 24000,
        updatedAt: now.subtract(const Duration(minutes: 15)),
        cues: const [
          SubtitleCue(
            id: 'c1',
            startMs: 500,
            endMs: 4200,
            text: 'மழை பெய்யும் இந்த மாலை மிகவும் அழகாக இருக்கிறது.',
            translation: 'This rainy evening feels so peaceful.',
          ),
          SubtitleCue(
            id: 'c2',
            startMs: 4800,
            endMs: 9000,
            text: 'நாம் இங்கே சூடாக ஒரு டீ குடிக்கலாமா?',
            translation: 'Shall we have a hot cup of tea here?',
          ),
          SubtitleCue(
            id: 'c3',
            startMs: 9800,
            endMs: 14500,
            text: 'சரி, ஆனால் ரயில் வர இன்னும் பத்து நிமிடங்களே உள்ளன.',
            translation: 'Sure, but the train arrives in ten minutes.',
          ),
          SubtitleCue(
            id: 'c4',
            startMs: 15200,
            endMs: 21000,
            text: 'அப்படியானால், சீக்கிரமாகச் சென்று விடுவோம்!',
            translation: 'In that case, let us hurry!',
          ),
        ],
      ),
      SubtitleProject(
        id: 'proj-city-lights',
        title: 'City Lights Trailer',
        videoName: 'city_lights_trailer.mp4',
        language: 'Hindi',
        secondaryLanguage: 'English',
        durationMs: 18000,
        updatedAt: now.subtract(const Duration(hours: 3)),
        cues: const [
          SubtitleCue(
            id: 'h1',
            startMs: 1000,
            endMs: 5000,
            text: 'हर बड़े शहर की अपनी एक कहानी होती है।',
            translation: 'Every big city has a story of its own.',
          ),
          SubtitleCue(
            id: 'h2',
            startMs: 5800,
            endMs: 10800,
            text: 'क्या तुम अपने सपनों का पीछा करने के लिए तैयार हो?',
            translation: 'Are you ready to chase your dreams?',
          ),
          SubtitleCue(
            id: 'h3',
            startMs: 11500,
            endMs: 16500,
            text: 'इस शुक्रवार, सिनेमाघरों में आ रही है नई शुरुआत।',
            translation: 'This Friday, a new beginning arrives in theaters.',
          ),
        ],
      ),
    ];
  }
}
