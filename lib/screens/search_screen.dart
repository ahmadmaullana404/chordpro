import "package:flutter/material.dart";
import "../models/song_model.dart";
import "../services/chord_fetcher_service.dart";
import "player_screen.dart";

class SearchScreen extends StatefulWidget {
  final AppSettings settings;
  final Set<String> offlineIds;
  final Future<void> Function(SongItem song) onSaveOffline;
  final VoidCallback onOpenSettings;

  const SearchScreen({
    super.key,
    required this.settings,
    required this.offlineIds,
    required this.onSaveOffline,
    required this.onOpenSettings,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ChordFetcherService _fetcher = ChordFetcherService();
  final List<String> _chips = ["Peterpan", "Sheila On 7", "Dewa 19", "NOAH"];

  List<SongItem> _results = [];
  bool _loading = false;
  String? _activeChip;

  @override
  void initState() {
    super.initState();
    _runSearch("");
  }

  Future<void> _runSearch(String query) async {
    setState(() => _loading = true);
    final items = await _fetcher.searchOnline(query);
    if (!mounted) return;
    setState(() {
      _results = items;
      _loading = false;
    });
  }

  Future<void> _openSong(SongItem item) async {
    final fullSong = await _fetcher.fetchSongDetail(item);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          song: fullSong,
          settings: widget.settings,
          isSavedOffline: widget.offlineIds.contains(fullSong.id),
          onToggleSaveOffline: () async {
            await widget.onSaveOffline(fullSong);
            if (mounted) setState(() {});
          },
          onOpenSettings: widget.onOpenSettings,
        ),
      ),
    );
  }

  Future<void> _saveSong(SongItem item) async {
    final fullSong = await _fetcher.fetchSongDetail(item);
    await widget.onSaveOffline(fullSong);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${fullSong.title} disimpan ke Offline"),
        backgroundColor: const Color(0xFF1A1D24),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111318),
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(Icons.queue_music, color: Color(0xFF5865F2), size: 22),
            const SizedBox(width: 8),
            const Text(
              "ChordPro",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              "by Isan",
              style: TextStyle(
                color: Color(0xFF8B92A5),
                fontSize: 13,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D24),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF2A2F3A)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, color: Color(0xFFF59E0B), size: 8),
                  SizedBox(width: 6),
                  Text(
                    "Online",
                    style: TextStyle(
                      color: Color(0xFFD0D5E2),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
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
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              onSubmitted: _runSearch,
              decoration: InputDecoration(
                hintText: "Cari judul lagu atau penyanyi...",
                hintStyle: const TextStyle(color: Color(0xFF8B92A5)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF8B92A5)),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF8B92A5)),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _activeChip = null);
                          _runSearch("");
                        },
                      )
                    : null,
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
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _chips.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final chip = _chips[idx];
                final selected = _activeChip == chip;
                return GestureDetector(
                  onTap: () {
                    final next = selected ? null : chip;
                    setState(() {
                      _activeChip = next;
                      _searchCtrl.text = next ?? "";
                    });
                    _runSearch(next ?? "");
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF5865F2) : const Color(0xFF1A1D24),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: selected ? const Color(0xFF5865F2) : const Color(0xFF2A2F3A),
                      ),
                    ),
                    child: Text(
                      chip,
                      style: TextStyle(
                        color: selected ? Colors.white : const Color(0xFFD0D5E2),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  "Online Results",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  "${_results.length} TRACKS",
                  style: const TextStyle(
                    color: Color(0xFF8B92A5),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontFamily: "monospace",
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF5865F2)),
                  )
                : _results.isEmpty
                    ? const Center(
                        child: Text(
                          "Lagu tidak ditemukan",
                          style: TextStyle(color: Color(0xFF8B92A5)),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _results.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                          color: Color(0xFF2A2F3A),
                        ),
                        itemBuilder: (_, index) {
                          final song = _results[index];
                          final saved = widget.offlineIds.contains(song.id);
                          return ListTile(
                            onTap: () => _openSong(song),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    song.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1A1D24),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(color: const Color(0xFF2A2F3A)),
                                  ),
                                  child: Text(
                                    song.source,
                                    style: const TextStyle(
                                      color: Color(0xFFF59E0B),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: "monospace",
                                    ),
                                  ),
                                ),
                              ],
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
                            trailing: GestureDetector(
                              onTap: () => _saveSong(song),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: saved
                                      ? const Color(0xFF5865F2).withValues(alpha: 0.18)
                                      : const Color(0xFF1A1D24),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: saved
                                        ? const Color(0xFF5865F2)
                                        : const Color(0xFF2A2F3A),
                                  ),
                                ),
                                child: Icon(
                                  saved
                                      ? Icons.bookmark_added_outlined
                                      : Icons.bookmark_add_outlined,
                                  color: saved
                                      ? const Color(0xFF5865F2)
                                      : const Color(0xFFD0D5E2),
                                  size: 20,
                                ),
                              ),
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
