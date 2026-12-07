import "package:flutter/material.dart";
import "../models/song_model.dart";
import "player_screen.dart";

class LibraryScreen extends StatefulWidget {
  final AppSettings settings;
  final List<SongItem> offlineSongs;
  final Future<void> Function(String songId) onDeleteSong;
  final Future<void> Function(SongItem song) onSaveSong;
  final VoidCallback onOpenSettings;

  const LibraryScreen({
    super.key,
    required this.settings,
    required this.offlineSongs,
    required this.onDeleteSong,
    required this.onSaveSong,
    required this.onOpenSettings,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _filter = "";

  @override
  Widget build(BuildContext context) {
    final filtered = widget.offlineSongs.where((song) {
      if (_filter.trim().isEmpty) return true;
      final q = _filter.toLowerCase();
      return song.title.toLowerCase().contains(q) ||
          song.artist.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111318),
        elevation: 0,
        titleSpacing: 16,
        title: const Row(
          children: [
            Icon(Icons.queue_music, color: Color(0xFF5865F2), size: 22),
            SizedBox(width: 8),
            Text(
              "ChordPro by Isan",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onOpenSettings,
            icon: const Icon(Icons.settings_outlined, color: Color(0xFFD0D5E2)),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    "Lagu Tersimpan\n(Offline)",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D24),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF2A2F3A)),
                  ),
                  child: Text(
                    "${widget.offlineSongs.length}\nLagu",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFD0D5E2),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              onChanged: (v) => setState(() => _filter = v),
              decoration: InputDecoration(
                hintText: "Filter lagu tersimpan...",
                hintStyle: const TextStyle(color: Color(0xFF8B92A5)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF8B92A5)),
                filled: true,
                fillColor: const Color(0xFF1A1D24),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF2A2F3A)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF5865F2), width: 1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      "Belum ada lagu offline tersimpan",
                      style: TextStyle(color: Color(0xFF8B92A5)),
                    ),
                  )
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: Color(0xFF2A2F3A),
                    ),
                    itemBuilder: (_, idx) {
                      final song = filtered[idx];
                      return ListTile(
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PlayerScreen(
                                song: song,
                                settings: widget.settings,
                                isSavedOffline: true,
                                onToggleSaveOffline: () =>
                                    widget.onDeleteSong(song.id),
                                onOpenSettings: widget.onOpenSettings,
                              ),
                            ),
                          );
                        },
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        title: Text(
                          song.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            song.artist,
                            style: const TextStyle(
                              color: Color(0xFF8B92A5),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1D24),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFF2A2F3A)),
                              ),
                              child: const Text(
                                "OFFLINE",
                                style: TextStyle(
                                  color: Color(0xFFF59E0B),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: "monospace",
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => widget.onDeleteSong(song.id),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Color(0xFF8B92A5),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
