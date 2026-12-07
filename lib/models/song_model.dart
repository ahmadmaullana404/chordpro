class ChordLine {
  final String? chords;
  final String lyric;
  final String? section;

  const ChordLine({
    this.chords,
    required this.lyric,
    this.section,
  });

  List<String> get extractedChords {
    if (chords == null || chords!.trim().isEmpty) return [];
    final tokens = chords!.trim().split(RegExp(r"\s+"));
    return tokens
        .where((t) => RegExp(r"^[A-G][#b]?(m|maj|min|dim|aug|sus|add)?[0-9]*(/[A-G][#b]?)?$").hasMatch(t))
        .toList();
  }

  Map<String, dynamic> toJson() => {
        "chords": chords,
        "lyric": lyric,
        "section": section,
      };

  factory ChordLine.fromJson(Map<String, dynamic> json) => ChordLine(
        chords: json["chords"] as String?,
        lyric: (json["lyric"] as String?) ?? "",
        section: json["section"] as String?,
      );
}

class SongItem {
  final String id;
  final String title;
  final String artist;
  final String source;
  final String defaultKey;
  final double scrollSpeed;
  final double chordIntervalSec;
  final List<ChordLine> lines;
  final String? remoteUrl;

  const SongItem({
    required this.id,
    required this.title,
    required this.artist,
    required this.source,
    this.defaultKey = "C",
    this.scrollSpeed = 1.0,
    this.chordIntervalSec = 3.0,
    required this.lines,
    this.remoteUrl,
  });

  SongItem copyWith({
    String? id,
    String? title,
    String? artist,
    String? source,
    String? defaultKey,
    double? scrollSpeed,
    double? chordIntervalSec,
    List<ChordLine>? lines,
    String? remoteUrl,
  }) {
    return SongItem(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      source: source ?? this.source,
      defaultKey: defaultKey ?? this.defaultKey,
      scrollSpeed: scrollSpeed ?? this.scrollSpeed,
      chordIntervalSec: chordIntervalSec ?? this.chordIntervalSec,
      lines: lines ?? this.lines,
      remoteUrl: remoteUrl ?? this.remoteUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "artist": artist,
        "source": source,
        "defaultKey": defaultKey,
        "scrollSpeed": scrollSpeed,
        "chordIntervalSec": chordIntervalSec,
        "lines": lines.map((e) => e.toJson()).toList(),
        "remoteUrl": remoteUrl,
      };

  factory SongItem.fromJson(Map<String, dynamic> json) => SongItem(
        id: (json["id"] as String?) ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: (json["title"] as String?) ?? "Tanpa Judul",
        artist: (json["artist"] as String?) ?? "Unknown",
        source: (json["source"] as String?) ?? "CHORDTELA",
        defaultKey: (json["defaultKey"] as String?) ?? "C",
        scrollSpeed: ((json["scrollSpeed"] as num?) ?? 1.0).toDouble(),
        chordIntervalSec: ((json["chordIntervalSec"] as num?) ?? 3.0).toDouble(),
        lines: ((json["lines"] as List<dynamic>?) ?? [])
            .map((e) => ChordLine.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        remoteUrl: json["remoteUrl"] as String?,
      );
}

class AppSettings {
  final bool threeBoxesEnabled;
  final String chordMode;
  final double defaultScrollSpeed;
  final double defaultTimerSec;
  final double fontSize;
  final bool keepScreenAwake;

  const AppSettings({
    this.threeBoxesEnabled = true,
    this.chordMode = "scroll",
    this.defaultScrollSpeed = 1.0,
    this.defaultTimerSec = 3.0,
    this.fontSize = 18.0,
    this.keepScreenAwake = true,
  });

  AppSettings copyWith({
    bool? threeBoxesEnabled,
    String? chordMode,
    double? defaultScrollSpeed,
    double? defaultTimerSec,
    double? fontSize,
    bool? keepScreenAwake,
  }) {
    return AppSettings(
      threeBoxesEnabled: threeBoxesEnabled ?? this.threeBoxesEnabled,
      chordMode: chordMode ?? this.chordMode,
      defaultScrollSpeed: defaultScrollSpeed ?? this.defaultScrollSpeed,
      defaultTimerSec: defaultTimerSec ?? this.defaultTimerSec,
      fontSize: fontSize ?? this.fontSize,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
    );
  }
}
