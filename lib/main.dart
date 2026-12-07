import "package:flutter/material.dart";
import "models/song_model.dart";
import "screens/library_screen.dart";
import "screens/search_screen.dart";
import "screens/settings_screen.dart";
import "services/storage_service.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChordProApp());
}

class ChordProApp extends StatelessWidget {
  const ChordProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "ChordPro",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF111318),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF5865F2),
          secondary: Color(0xFFF59E0B),
          surface: Color(0xFF1A1D24),
        ),
        useMaterial3: true,
      ),
      home: const ChordProShell(),
    );
  }
}

class ChordProShell extends StatefulWidget {
  const ChordProShell({super.key});

  @override
  State<ChordProShell> createState() => _ChordProShellState();
}

class _ChordProShellState extends State<ChordProShell> {
  final StorageService _storage = StorageService();
  int _navIndex = 0;
  AppSettings _settings = const AppSettings();
  List<SongItem> _offlineSongs = [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final s = await _storage.loadSettings();
    final songs = await _storage.loadOfflineSongs();
    if (!mounted) return;
    setState(() {
      _settings = s;
      _offlineSongs = songs;
      _ready = true;
    });
  }

  Future<void> _saveOfflineSong(SongItem song) async {
    await _storage.upsertOfflineSong(song);
    final songs = await _storage.loadOfflineSongs();
    if (!mounted) return;
    setState(() => _offlineSongs = songs);
  }

  Future<void> _deleteOfflineSong(String id) async {
    await _storage.removeOfflineSong(id);
    final songs = await _storage.loadOfflineSongs();
    if (!mounted) return;
    setState(() => _offlineSongs = songs);
  }

  Future<void> _clearOfflineSongs() async {
    await _storage.clearOfflineSongs();
    if (!mounted) return;
    setState(() => _offlineSongs = []);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Semua data lagu offline dihapus"),
        backgroundColor: Color(0xFF1A1D24),
      ),
    );
  }

  Future<void> _updateSettings(AppSettings next) async {
    await _storage.saveSettings(next);
    if (!mounted) return;
    setState(() => _settings = next);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        backgroundColor: Color(0xFF111318),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF5865F2)),
        ),
      );
    }

    final offlineIds = _offlineSongs.map((e) => e.id).toSet();
    final pages = [
      SearchScreen(
        settings: _settings,
        offlineIds: offlineIds,
        onSaveOffline: _saveOfflineSong,
        onOpenSettings: () => setState(() => _navIndex = 2),
      ),
      LibraryScreen(
        settings: _settings,
        offlineSongs: _offlineSongs,
        onDeleteSong: _deleteOfflineSong,
        onSaveSong: _saveOfflineSong,
        onOpenSettings: () => setState(() => _navIndex = 2),
      ),
      SettingsScreen(
        settings: _settings,
        onUpdateSettings: _updateSettings,
        onClearOffline: _clearOfflineSongs,
      ),
    ];

    return Scaffold(
      body: pages[_navIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF111318),
          border: Border(
            top: BorderSide(color: Color(0xFF2A2F3A), width: 1),
          ),
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: const Color(0xFF111318),
          indicatorColor: const Color(0xFF5865F2),
          selectedIndex: _navIndex,
          onDestinationSelected: (idx) => setState(() => _navIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.search),
              label: "Search",
            ),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              label: "Library",
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              label: "Settings",
            ),
          ],
        ),
      ),
    );
  }
}
