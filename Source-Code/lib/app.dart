import 'package:material_ui/material_ui.dart';

import 'models/subtitle_project.dart';
import 'screens/editor_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/preview_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/project_store.dart';
import 'theme/app_theme.dart';

class SubtitleStudioApp extends StatefulWidget {
  const SubtitleStudioApp({super.key});

  @override
  State<SubtitleStudioApp> createState() => _SubtitleStudioAppState();
}

class _SubtitleStudioAppState extends State<SubtitleStudioApp> {
  final ProjectStore _store = ProjectStore();
  ThemeMode _themeMode = ThemeMode.light;
  bool _showWelcome = true;
  bool _showRegister = false;
  bool _showLogin = false;
  int _selectedIndex = 0;
  String _preferredLanguage = 'Tamil';
  List<SubtitleProject> _projects = ProjectStore.sampleProjects();
  String? _selectedProjectId;

  @override
  void initState() {
    super.initState();
    _selectedProjectId = _projects.isNotEmpty ? _projects.first.id : null;
    _loadSavedProjects();
  }

  Future<void> _loadSavedProjects() async {
    final loaded = await _store.loadProjects();
    if (!mounted) return;
    setState(() {
      _projects = loaded;
      _selectedProjectId ??= loaded.isNotEmpty ? loaded.first.id : null;
    });
  }

  void _saveAndSet(List<SubtitleProject> next, {String? selectId, int? tab}) {
    setState(() {
      _projects = next;
      if (selectId != null) _selectedProjectId = selectId;
      if (tab != null) _selectedIndex = tab;
    });
    _store.saveProjects(next);
  }

  SubtitleProject? get _activeProject {
    if (_projects.isEmpty) return null;
    return _projects.where((p) => p.id == _selectedProjectId).firstOrNull ?? _projects.first;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;
    final activeProject = _activeProject;

    final screens = <Widget>[
      HomeScreen(
        projects: _projects,
        selectedProjectId: activeProject?.id,
        isDark: isDark,
        onToggleTheme: () => setState(() {
          _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
        }),
        onOpenProject: (project) => setState(() {
          _selectedProjectId = project.id;
          _selectedIndex = 1;
        }),
        onCreateProject: (project) {
          _saveAndSet([project, ..._projects], selectId: project.id, tab: 1);
        },
        onDeleteProject: (id) {
          final next = _projects.where((p) => p.id != id).toList();
          final nextSelected = _selectedProjectId == id
              ? (next.isNotEmpty ? next.first.id : null)
              : _selectedProjectId;
          _saveAndSet(next, selectId: nextSelected);
        },
      ),
      EditorScreen(
        project: activeProject,
        projects: _projects,
        onSelectProject: (id) => setState(() => _selectedProjectId = id),
        onUpdateProject: (updated) {
          final next = _projects.map((p) => p.id == updated.id ? updated : p).toList();
          _saveAndSet(next);
        },
      ),
      PreviewScreen(
        project: activeProject,
        onUpdateProject: (updated) {
          final next = _projects.map((p) => p.id == updated.id ? updated : p).toList();
          _saveAndSet(next);
        },
      ),
      ProfileScreen(
        projectCount: _projects.length,
        totalCues: _projects.fold<int>(0, (sum, p) => sum + p.cues.length),
        isDark: isDark,
        preferredLanguage: _preferredLanguage,
        onPreferredLanguageChanged: (lang) => setState(() => _preferredLanguage = lang),
        onToggleTheme: () => setState(() {
          _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
        }),
        onLogout: () => setState(() {
          _showWelcome = true;
          _showLogin = false;
          _showRegister = false;
          _selectedIndex = 0;
        }),
      ),
    ];

    return MaterialApp(
      title: 'Subtitle Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _showRegister
          ? RegisterScreen(
              onBack: () => setState(() => _showRegister = false),
              onRegistered: () => setState(() {
                _showRegister = false;
                _showLogin = false;
                _showWelcome = false;
              }),
            )
          : _showLogin
              ? LoginScreen(
                  onBack: () => setState(() => _showLogin = false),
                  onGoToRegister: () => setState(() {
                    _showLogin = false;
                    _showRegister = true;
                  }),
                  onLoginSuccess: () => setState(() {
                    _showLogin = false;
                    _showWelcome = false;
                  }),
                )
              : _showWelcome
                  ? WelcomeScreen(
                      onGetStarted: () => setState(() => _showRegister = true),
                      onLoginSuccess: () => setState(() => _showLogin = true),
                    )
                  : Scaffold(
        body: IndexedStack(index: _selectedIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.translate_outlined),
              selectedIcon: Icon(Icons.translate_rounded),
              label: 'Translate',
            ),
            NavigationDestination(
              icon: Icon(Icons.rate_review_outlined),
              selectedIcon: Icon(Icons.rate_review_rounded),
              label: 'Review',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
