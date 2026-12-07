import "package:http/http.dart" as http;
import "../models/song_model.dart";
import "storage_service.dart";

class ChordFetcherService {
  static const _headers = {
    "User-Agent":
        "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36",
  };

  Future<List<SongItem>> searchOnline(String query) async {
    final trimmed = query.trim();
    final catalog = _builtInOnlineCatalog();
    List<SongItem> results = [];

    if (trimmed.isEmpty) {
      results = List.from(catalog);
    } else {
      final q = trimmed.toLowerCase();
      results = catalog
          .where((s) =>
              s.title.toLowerCase().contains(q) ||
              s.artist.toLowerCase().contains(q))
          .toList();
    }

    if (trimmed.isNotEmpty) {
      try {
        final uri = Uri.parse(
            "https://chordtela.com/?s=${Uri.encodeComponent(trimmed)}");
        final resp = await http.get(uri, headers: _headers).timeout(
              const Duration(seconds: 6),
            );
        if (resp.statusCode == 200) {
          final parsed = _parseSearchHtml(resp.body, trimmed);
          if (parsed.isNotEmpty) {
            final ids = results.map((e) => e.id).toSet();
            for (final item in parsed) {
              if (!ids.contains(item.id)) {
                results.add(item);
              }
            }
          }
        }
      } catch (_) {}
    }

    return results;
  }

  Future<SongItem> fetchSongDetail(SongItem item) async {
    if (item.lines.isNotEmpty) return item;
    if (item.remoteUrl != null && item.remoteUrl!.isNotEmpty) {
      try {
        final resp = await http
            .get(Uri.parse(item.remoteUrl!), headers: _headers)
            .timeout(const Duration(seconds: 7));
        if (resp.statusCode == 200) {
          final chordText = _extractChordBlock(resp.body);
          if (chordText != null && chordText.trim().isNotEmpty) {
            return item.copyWith(lines: parseRawChordText(chordText));
          }
        }
      } catch (_) {}
    }

    return item.copyWith(
      lines: parseRawChordText("[VERSE]\nC           G\nLagu ${item.title} - ${item.artist}\nAm          F\nSiap dimainkan dengan auto scroll dan 3 kotak chord\nC           G\nSimpan ke offline agar tetap bisa dibuka tanpa internet"),
    );
  }

  List<SongItem> _parseSearchHtml(String html, String query) {
    final matches = RegExp(
      "<a[^>]+href=[\"'](https?://chordtela\\.com/chord/[^\"']+)[\"'][^>]*>([^<]+)</a>",
      caseSensitive: false,
    ).allMatches(html);

    final List<SongItem> items = [];
    final seen = <String>{};

    for (final m in matches) {
      final url = m.group(1)!;
      final rawTitle = _decodeHtml(m.group(2)!.trim());
      if (rawTitle.isEmpty || seen.contains(url)) continue;
      seen.add(url);

      String title = rawTitle;
      String artist = query;
      final dashSplit = rawTitle.split(" - ");
      if (dashSplit.length >= 2) {
        artist = dashSplit.first.trim();
        title = dashSplit.sublist(1).join(" - ").trim();
      }

      items.add(
        SongItem(
          id: "ct_${url.hashCode}",
          title: title,
          artist: artist,
          source: "CHORDTELA",
          defaultKey: "C",
          lines: const [],
          remoteUrl: url,
        ),
      );
      if (items.length >= 12) break;
    }
    return items;
  }

  String? _extractChordBlock(String html) {
    final preMatch = RegExp("<pre[^>]*>([\\s\\S]*?)</pre>", caseSensitive: false)
        .firstMatch(html);
    if (preMatch != null) {
      return _decodeHtml(_stripTags(preMatch.group(1)!));
    }
    return null;
  }

  String _stripTags(String input) => input.replaceAll(RegExp("<[^>]+>"), "");

  String _decodeHtml(String input) => input
      .replaceAll("&amp;", "&")
      .replaceAll("&lt;", "<")
      .replaceAll("&gt;", ">")
      .replaceAll("&quot;", "\"")
      .replaceAll("&#39;", "'")
      .replaceAll("&nbsp;", " ");

  static List<ChordLine> parseRawChordText(String raw) {
    final lines = raw.replaceAll("\r\n", "\n").split("\n");
    final List<ChordLine> parsed = [];
    String? currentSection;
    String? pendingChords;

    final sectionRegex = RegExp(
      r"^\[?(INTRO|VERSE\s*\d*|PRE-?CHORUS|CHORUS|BRIDGE|INTERLUDE|OUTRO)\]?$",
      caseSensitive: false,
    );

    bool isChordLine(String line) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) return false;
      final tokens = trimmed.split(RegExp(r"\s+"));
      if (tokens.isEmpty) return false;
      int chordCount = 0;
      for (final t in tokens) {
        if (RegExp(r"^[A-G][#b]?(m|maj|min|dim|aug|sus|add)?[0-9]*(/[A-G][#b]?)?$")
            .hasMatch(t)) {
          chordCount++;
        }
      }
      return chordCount > 0 && chordCount >= (tokens.length / 2);
    }

    for (final rawLine in lines) {
      final trimmed = rawLine.trim();
      if (trimmed.isEmpty) {
        if (pendingChords != null) {
          parsed.add(ChordLine(
            section: currentSection,
            chords: pendingChords,
            lyric: "",
          ));
          currentSection = null;
          pendingChords = null;
        }
        continue;
      }

      if (sectionRegex.hasMatch(trimmed)) {
        currentSection = trimmed.replaceAll(RegExp(r"[\[\]]"), "").toUpperCase();
        continue;
      }

      if (isChordLine(trimmed)) {
        if (pendingChords != null) {
          parsed.add(ChordLine(
            section: currentSection,
            chords: pendingChords,
            lyric: "",
          ));
          currentSection = null;
        }
        pendingChords = trimmed;
      } else {
        parsed.add(ChordLine(
          section: currentSection,
          chords: pendingChords,
          lyric: trimmed,
        ));
        currentSection = null;
        pendingChords = null;
      }
    }

    if (pendingChords != null) {
      parsed.add(ChordLine(
        section: currentSection,
        chords: pendingChords,
        lyric: "",
      ));
    }

    return parsed;
  }

  List<SongItem> _builtInOnlineCatalog() {
    final samples = StorageService.sampleSongs();
    return [
      ...samples,
      SongItem(
        id: "online-yang-terdalam",
        title: "Yang Terdalam",
        artist: "Peterpan",
        source: "CHORDONESIA",
        defaultKey: "C",
        lines: parseRawChordText("[VERSE]\nC           Em\nBila kuingat lelah langkah kaki ini\nF           G\nSemua bagai bermimpi\nC           Em\nTak pernah kuduga kau kan pergi\nF           G\nMeninggalkan rasa ini\n\n[CHORUS]\nC           Em\nDan bila nanti kau kembali\nF           G\nKu masih di sini menanti"),
      ),
      SongItem(
        id: "online-separuh-aku",
        title: "Separuh Aku",
        artist: "NOAH",
        source: "CHORDTELA",
        defaultKey: "Am",
        lines: parseRawChordText("[VERSE]\nAm          F\nDengar larut malam memanggil namamu\nC           G\nSeperti embun pagi yang membasahi kalbu\nAm          F\nTak ada lagi yang bisa ku lakukan\nC           G\nSelain merindukanmu"),
      ),
    ];
  }
}
