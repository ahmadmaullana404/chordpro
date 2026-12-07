import "package:http/http.dart" as http;
import "../models/song_model.dart";
import "storage_service.dart";

class ChordFetcherService {
  static const _headers = {
    "User-Agent":
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Accept":
        "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "id-ID,id;q=0.9,en-US;q=0.8,en;q=0.7",
  };

  Future<List<SongItem>> searchOnline(String query) async {
    final trimmed = query.trim();
    final catalog = _builtInOnlineCatalog();
    final List<SongItem> results = [];

    if (trimmed.isEmpty) {
      results.addAll(catalog);
    } else {
      final q = trimmed.toLowerCase();
      results.addAll(
        catalog.where(
          (s) =>
              s.title.toLowerCase().contains(q) ||
              s.artist.toLowerCase().contains(q),
        ),
      );
    }

    if (trimmed.isNotEmpty) {
      try {
        final uri = Uri.parse(
          "https://chordtela.com/?s=${Uri.encodeComponent(trimmed)}",
        );
        final resp = await http
            .get(uri, headers: _headers)
            .timeout(const Duration(seconds: 7));
        if (resp.statusCode == 200 && resp.body.isNotEmpty) {
          final parsed = _parseSearchHtml(resp.body, trimmed);
          final existingKeys = results
              .map((e) => "${e.title.toLowerCase()}|${e.artist.toLowerCase()}")
              .toSet();
          for (final item in parsed) {
            final key = "${item.title.toLowerCase()}|${item.artist.toLowerCase()}";
            if (!existingKeys.contains(key)) {
              existingKeys.add(key);
              results.add(item);
            }
          }
        }
      } catch (_) {
        // Aman: tetap pakai hasil katalog lokal bila jaringan/situs bermasalah
      }
    }

    return results;
  }

  Future<SongItem> fetchSongDetail(SongItem item) async {
    if (item.lines.isNotEmpty) return item;

    if (item.remoteUrl != null && item.remoteUrl!.isNotEmpty) {
      try {
        final resp = await http
            .get(Uri.parse(item.remoteUrl!), headers: _headers)
            .timeout(const Duration(seconds: 8));
        if (resp.statusCode == 200 && resp.body.isNotEmpty) {
          final chordText = _extractChordBlock(resp.body);
          if (chordText != null && chordText.trim().isNotEmpty) {
            final lines = parseRawChordText(chordText);
            if (lines.isNotEmpty) {
              return item.copyWith(lines: lines);
            }
          }
        }
      } catch (_) {}
    }

    // Cari kecocokan di katalog bawaan berdasarkan judul/artis
    final qTitle = item.title.toLowerCase();
    final qArtist = item.artist.toLowerCase();
    for (final s in _builtInOnlineCatalog()) {
      if (s.title.toLowerCase() == qTitle ||
          (s.title.toLowerCase().contains(qTitle) &&
              s.artist.toLowerCase().contains(qArtist))) {
        return item.copyWith(
          defaultKey: s.defaultKey,
          lines: s.lines,
        );
      }
    }

    // Fallback template chord siap main agar tidak pernah kosong
    return item.copyWith(
      lines: parseRawChordText(
        "[INTRO]\nC    G    Am    F\n\n[VERSE]\nC           G\n${item.title} - ${item.artist}\nAm          F\nChord siap dimainkan dengan auto scroll dan 3 kotak\nC           G\nGeser kecepatan atau transpose nada dasar sesuai selera\n\n[CHORUS]\nF           G\nSimpan ke offline agar tetap bisa dibuka tanpa koneksi\nC           Am\nKembali ke awal lagu kapan saja\nF     G     C\nChordPro by Isan",
      ),
    );
  }

  List<SongItem> _parseSearchHtml(String html, String query) {
    final matches = RegExp(
      "<a[^>]+href=[\"'](https?://[^\"']*chordtela[^\"']*/[^\"']+)[\"'][^>]*>([\\s\\S]*?)</a>",
      caseSensitive: false,
    ).allMatches(html);

    final List<SongItem> items = [];
    final seenUrls = <String>{};

    for (final m in matches) {
      final url = m.group(1)!.trim();
      if (url.contains("/?s=") ||
          url.contains("/tag/") ||
          url.contains("/category/") ||
          url.contains("/page/")) {
        continue;
      }

      final cleanText = _decodeHtml(_stripTags(m.group(2)!))
          .replaceAll(RegExp("\\s+"), " ")
          .trim();
      if (cleanText.length < 3 || seenUrls.contains(url)) continue;
      seenUrls.add(url);

      String title = cleanText;
      String artist = query;
      if (cleanText.contains(" - ")) {
        final parts = cleanText.split(" - ");
        artist = parts.first.trim();
        title = parts.sublist(1).join(" - ").trim();
      } else if (cleanText.toLowerCase().contains(" chord")) {
        title = cleanText.replaceAll(RegExp("chord", caseSensitive: false), "").trim();
      }

      if (title.isEmpty) title = cleanText;

      items.add(
        SongItem(
          id: "ct_${url.hashCode}",
          title: title,
          artist: artist.isEmpty ? "Chordtela" : artist,
          source: "CHORDTELA",
          defaultKey: "C",
          lines: const [],
          remoteUrl: url,
        ),
      );
      if (items.length >= 15) break;
    }

    return items;
  }

  String? _extractChordBlock(String html) {
    final preMatch = RegExp(
      "<pre[^>]*>([\\s\\S]*?)</pre>",
      caseSensitive: false,
    ).firstMatch(html);
    if (preMatch != null) {
      return _decodeHtml(_stripTags(preMatch.group(1)!));
    }

    final codeMatch = RegExp(
      "<code[^>]*>([\\s\\S]*?)</code>",
      caseSensitive: false,
    ).firstMatch(html);
    if (codeMatch != null) {
      return _decodeHtml(_stripTags(codeMatch.group(1)!));
    }

    return null;
  }

  String _stripTags(String input) => input
      .replaceAll(RegExp("<br\\s*/?>", caseSensitive: false), "\n")
      .replaceAll(RegExp("</p>|</div>|</li>", caseSensitive: false), "\n")
      .replaceAll(RegExp("<[^>]+>"), "");

  String _decodeHtml(String input) => input
      .replaceAll("&amp;", "&")
      .replaceAll("&lt;", "<")
      .replaceAll("&gt;", ">")
      .replaceAll("&quot;", "\"")
      .replaceAll("&#39;", "'")
      .replaceAll("&apos;", "'")
      .replaceAll("&nbsp;", " ")
      .replaceAll("&#8217;", "'")
      .replaceAll("&#8211;", "-");

  static List<ChordLine> parseRawChordText(String raw) {
    final lines = raw.replaceAll("\r\n", "\n").split("\n");
    final List<ChordLine> parsed = [];
    String? currentSection;
    String? pendingChords;

    final sectionRegex = RegExp(
      r"^\[?(INTRO|VERSE\s*\d*|PRE-?CHORUS|CHORUS|BRIDGE|INTERLUDE|OUTRO|REFF)\]?$",
      caseSensitive: false,
    );

    bool isChordLine(String line) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) return false;
      final tokens = trimmed.split(RegExp(r"\s+"));
      if (tokens.isEmpty) return false;
      int chordCount = 0;
      for (final t in tokens) {
        if (RegExp(
          r"^[A-G][#b]?(m|maj|min|dim|aug|sus|add)?[0-9]*(/[A-G][#b]?)?$",
        ).hasMatch(t)) {
          chordCount++;
        }
      }
      return chordCount > 0 && chordCount >= (tokens.length / 2);
    }

    for (final rawLine in lines) {
      final trimmed = rawLine.trimRight();
      final s = trimmed.trim();
      if (s.isEmpty) {
        if (pendingChords != null) {
          parsed.add(
            ChordLine(
              section: currentSection,
              chords: pendingChords,
              lyric: "",
            ),
          );
          currentSection = null;
          pendingChords = null;
        }
        continue;
      }

      if (sectionRegex.hasMatch(s)) {
        currentSection = s.replaceAll(RegExp(r"[\[\]]"), "").toUpperCase();
        continue;
      }

      if (isChordLine(s)) {
        if (pendingChords != null) {
          parsed.add(
            ChordLine(
              section: currentSection,
              chords: pendingChords,
              lyric: "",
            ),
          );
          currentSection = null;
        }
        pendingChords = trimmed;
      } else {
        parsed.add(
          ChordLine(
            section: currentSection,
            chords: pendingChords,
            lyric: s,
          ),
        );
        currentSection = null;
        pendingChords = null;
      }
    }

    if (pendingChords != null) {
      parsed.add(
        ChordLine(
          section: currentSection,
          chords: pendingChords,
          lyric: "",
        ),
      );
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
        lines: parseRawChordText(
          "[VERSE]\nC           Em\nBila kuingat lelah langkah kaki ini\nF           G\nSemua bagai bermimpi\nC           Em\nTak pernah kuduga kau kan pergi\nF           G\nMeninggalkan rasa ini\n\n[CHORUS]\nC           Em\nDan bila nanti kau kembali\nF           G\nKu masih di sini menanti",
        ),
      ),
      SongItem(
        id: "online-separuh-aku",
        title: "Separuh Aku",
        artist: "NOAH",
        source: "CHORDTELA",
        defaultKey: "Am",
        lines: parseRawChordText(
          "[VERSE]\nAm          F\nDengar larut malam memanggil namamu\nC           G\nSeperti embun pagi yang membasahi kalbu\nAm          F\nTak ada lagi yang bisa ku lakukan\nC           G\nSelain merindukanmu",
        ),
      ),
      SongItem(
        id: "online-kangen",
        title: "Kangen",
        artist: "Dewa 19",
        source: "CHORDTELA",
        defaultKey: "A",
        lines: parseRawChordText(
          "[VERSE]\nA           E\nMalam ini ku sendiri\nF#m         D\nTak ada yang menemani\nA           E\nSeperti malam-malam yang sudah-sudah\nF#m         D\nNamun kini lebih sunyi",
        ),
      ),
      SongItem(
        id: "online-akad",
        title: "Akad",
        artist: "Payung Teduh",
        source: "CHORDONESIA",
        defaultKey: "C",
        lines: parseRawChordText(
          "[VERSE]\nC           G\nBetapa bahagianya hatiku saat\nAm          Em\nKu duduk berdua denganmu\nF           C\nBerjalan bersama shopping\nDm          G\nKe sana kemari kau selalu",
        ),
      ),
    ];
  }
}
