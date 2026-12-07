import "dart:convert";
import "dart:io";
import "package:path_provider/path_provider.dart";
import "package:shared_preferences/shared_preferences.dart";
import "../models/song_model.dart";

class StorageService {
  static const String _jsonFileName = "offline_songs.json";
  static const String _kThreeBoxes = "cp_three_boxes_enabled";
  static const String _kChordMode = "cp_chord_mode";
  static const String _kDefaultSpeed = "cp_default_scroll_speed";
  static const String _kDefaultTimer = "cp_default_timer_sec";
  static const String _kFontSize = "cp_font_size";
  static const String _kWakeLock = "cp_keep_screen_awake";

  Future<File> _getOfflineFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File("${dir.path}/$_jsonFileName");
  }

  Future<List<SongItem>> loadOfflineSongs() async {
    try {
      final file = await _getOfflineFile();
      if (!await file.exists()) {
        final seed = sampleSongs();
        await saveOfflineSongs(seed);
        return seed;
      }
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => SongItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOfflineSongs(List<SongItem> songs) async {
    final file = await _getOfflineFile();
    final payload = jsonEncode(songs.map((e) => e.toJson()).toList());
    await file.writeAsString(payload, flush: true);
  }

  Future<void> upsertOfflineSong(SongItem song) async {
    final current = await loadOfflineSongs();
    final idx = current.indexWhere((s) => s.id == song.id);
    if (idx >= 0) {
      current[idx] = song;
    } else {
      current.insert(0, song);
    }
    await saveOfflineSongs(current);
  }

  Future<void> removeOfflineSong(String songId) async {
    final current = await loadOfflineSongs();
    current.removeWhere((s) => s.id == songId);
    await saveOfflineSongs(current);
  }

  Future<void> clearOfflineSongs() async {
    await saveOfflineSongs([]);
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      threeBoxesEnabled: prefs.getBool(_kThreeBoxes) ?? true,
      chordMode: prefs.getString(_kChordMode) ?? "scroll",
      defaultScrollSpeed: prefs.getDouble(_kDefaultSpeed) ?? 1.0,
      defaultTimerSec: prefs.getDouble(_kDefaultTimer) ?? 3.0,
      fontSize: prefs.getDouble(_kFontSize) ?? 18.0,
      keepScreenAwake: prefs.getBool(_kWakeLock) ?? true,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kThreeBoxes, settings.threeBoxesEnabled);
    await prefs.setString(_kChordMode, settings.chordMode);
    await prefs.setDouble(_kDefaultSpeed, settings.defaultScrollSpeed);
    await prefs.setDouble(_kDefaultTimer, settings.defaultTimerSec);
    await prefs.setDouble(_kFontSize, settings.fontSize);
    await prefs.setBool(_kWakeLock, settings.keepScreenAwake);
  }

  static List<SongItem> sampleSongs() {
    return [
      const SongItem(
        id: "sample-dan",
        title: "Dan",
        artist: "Sheila On 7",
        source: "CHORDTELA",
        defaultKey: "C",
        scrollSpeed: 1.0,
        chordIntervalSec: 3.0,
        lines: [
          ChordLine(section: "INTRO", chords: "C    G    Am    F", lyric: ""),
          ChordLine(section: "VERSE 1", chords: "C         G", lyric: "Dan... bila esok datang kembali"),
          ChordLine(chords: "Am              F", lyric: "Seperti sedia kala dimana kau bisa bercanda"),
          ChordLine(chords: "C         G", lyric: "Dan... perlahan kaupun lupakan aku"),
          ChordLine(chords: "Am              F", lyric: "Mimpi burukmu dimana t'lah kutancapkan duri tajam"),
          ChordLine(section: "PRE-CHORUS", chords: "Dm        G", lyric: "Kaupun menangis, menangis sedih"),
          ChordLine(chords: "Em        Am", lyric: "Maafkan aku..."),
          ChordLine(section: "CHORUS", chords: "C           G", lyric: "Dan bukan maksudku, bukan inginku"),
          ChordLine(chords: "Am          Em", lyric: "Melukaimu sadarkah kau di sini ku pun terluka"),
          ChordLine(chords: "F     G     C", lyric: "Melupakanmu, menepikanmu, maafkan aku..."),
        ],
      ),
      const SongItem(
        id: "sample-mungkin-nanti",
        title: "Mungkin Nanti",
        artist: "Peterpan",
        source: "CHORDTELA",
        defaultKey: "G",
        scrollSpeed: 1.0,
        chordIntervalSec: 3.0,
        lines: [
          ChordLine(section: "VERSE 1", chords: "G           Em", lyric: "Mungkin nanti ku kan datang"),
          ChordLine(chords: "C           D", lyric: "Membawa semua kata yang pernah terpendam"),
          ChordLine(chords: "G           Em", lyric: "Dan bila kau tak mau lagi"),
          ChordLine(chords: "C           D", lyric: "Menerima semua yang pernah ku beri"),
          ChordLine(section: "CHORUS", chords: "C           G", lyric: "Lepaskan semua yang kau inginkan"),
          ChordLine(chords: "Am          D", lyric: "Bila itu bisa membuatmu tenang"),
        ],
      ),
    ];
  }
}
