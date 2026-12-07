import "dart:async";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "../models/song_model.dart";
import "../services/chord_transposer.dart";
import "../widgets/three_chord_boxes.dart";

class PlayerScreen extends StatefulWidget {
  final SongItem song;
  final AppSettings settings;
  final bool isSavedOffline;
  final Future<void> Function() onToggleSaveOffline;
  final VoidCallback onOpenSettings;

  const PlayerScreen({
    super.key,
    required this.song,
    required this.settings,
    required this.isSavedOffline,
    required this.onToggleSaveOffline,
    required this.onOpenSettings,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final ScrollController _scrollCtrl = ScrollController();

  late bool _isPlaying;
  late double _scrollSpeed;
  late double _chordIntervalSec;
  late String _chordMode;
  late bool _threeBoxesEnabled;
  int _transposeSemitones = 0;
  int _activeLineIndex = 0;

  Timer? _scrollTimer;
  Timer? _chordTimer;
  late bool _savedOffline;

  @override
  void initState() {
    super.initState();
    _isPlaying = false;
    _scrollSpeed = widget.song.scrollSpeed > 0
        ? widget.song.scrollSpeed
        : widget.settings.defaultScrollSpeed;
    _chordIntervalSec = widget.song.chordIntervalSec > 0
        ? widget.song.chordIntervalSec
        : widget.settings.defaultTimerSec;
    _chordMode = widget.settings.chordMode;
    _threeBoxesEnabled = widget.settings.threeBoxesEnabled;
    _savedOffline = widget.isSavedOffline;

    _setKeepScreenOn(widget.settings.keepScreenAwake);
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_chordMode != "scroll" || !_scrollCtrl.hasClients) return;
    final totalLines = widget.song.lines.length;
    if (totalLines <= 1) return;
    final maxScroll = _scrollCtrl.position.maxScrollExtent;
    if (maxScroll <= 0) return;

    final ratio = (_scrollCtrl.offset / maxScroll).clamp(0.0, 1.0);
    final nextIdx = (ratio * (totalLines - 1)).round().clamp(0, totalLines - 1);
    if (nextIdx != _activeLineIndex) {
      setState(() => _activeLineIndex = nextIdx);
    }
  }

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _startPlayback();
    } else {
      _stopPlayback();
    }
  }

  void _startPlayback() {
    _stopPlayback();

    _scrollTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!_scrollCtrl.hasClients) return;
      final maxScroll = _scrollCtrl.position.maxScrollExtent;
      final nextOffset = _scrollCtrl.offset + (_scrollSpeed * 0.75);
      if (nextOffset >= maxScroll) {
        _scrollCtrl.jumpTo(maxScroll);
        setState(() => _isPlaying = false);
        _stopPlayback();
      } else {
        _scrollCtrl.jumpTo(nextOffset);
      }
    });

    if (_chordMode == "timer") {
      final ms = (_chordIntervalSec * 1000).round().clamp(400, 15000);
      _chordTimer = Timer.periodic(Duration(milliseconds: ms), (_) {
        if (widget.song.lines.isEmpty) return;
        setState(() {
          _activeLineIndex = (_activeLineIndex + 1) % widget.song.lines.length;
        });
      });
    }
  }

  void _stopPlayback() {
    _scrollTimer?.cancel();
    _chordTimer?.cancel();
  }

  List<String> _flatChordSequence() {
    final seq = <String>[];
    for (final line in widget.song.lines) {
      final transposedLine = ChordTransposer.transposeChordLine(
        line.chords,
        _transposeSemitones,
      );
      if (transposedLine != null && transposedLine.trim().isNotEmpty) {
        final tokens = transposedLine
            .trim()
            .split(RegExp(r"\s+"))
            .where((t) => RegExp(r"^[A-G][#b]?").hasMatch(t))
            .toList();
        seq.addAll(tokens);
      }
    }
    return seq;
  }


  static const MethodChannel _screenChannel = MethodChannel("com.isan.chordpro/screen");

  Future<void> _setKeepScreenOn(bool enabled) async {
    try {
      await _screenChannel.invokeMethod("setKeepScreenOn", {"enabled": enabled});
    } catch (_) {}
  }

  @override
  void dispose() {
    _stopPlayback();
    _setKeepScreenOn(false);
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chords = _flatChordSequence();
    final safeIdx = chords.isEmpty ? 0 : _activeLineIndex.clamp(0, chords.length - 1);
    final prevChord = (chords.isEmpty || safeIdx == 0) ? "-" : chords[safeIdx - 1];
    final currentChord = chords.isEmpty ? "-" : chords[safeIdx];
    final nextChord =
        (chords.isEmpty || safeIdx + 1 >= chords.length) ? "-" : chords[safeIdx + 1];

    final activeKey = ChordTransposer.transposeChord(
      widget.song.defaultKey,
      _transposeSemitones,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111318),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              widget.song.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF8B92A5),
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await widget.onToggleSaveOffline();
              if (!mounted) return;
              setState(() => _savedOffline = !_savedOffline);
            },
            icon: Icon(
              _savedOffline ? Icons.bookmark : Icons.bookmark_border,
              color: _savedOffline ? const Color(0xFFF59E0B) : Colors.white,
            ),
          ),
          IconButton(
            onPressed: widget.onOpenSettings,
            icon: const Icon(Icons.settings_outlined, color: Color(0xFFD0D5E2)),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_threeBoxesEnabled)
            ThreeChordBoxes(
              previousChord: prevChord,
              currentChord: currentChord,
              nextChord: nextChord,
              modeLabel: _chordMode == "timer"
                  ? "TIMER ${_chordIntervalSec.toStringAsFixed(1)}s"
                  : "SYNC SCROLL",
            ),
          if (_threeBoxesEnabled && _chordMode == "timer")
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: const BoxDecoration(
                color: Color(0xFF1A1D24),
                border: Border(
                  bottom: BorderSide(color: Color(0xFF2A2F3A)),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    "Interval Chord Lagu:",
                    style: TextStyle(color: Color(0xFF8B92A5), fontSize: 12),
                  ),
                  const Spacer(),
                  _MiniStepBtn(
                    label: "-",
                    onTap: () {
                      setState(() {
                        _chordIntervalSec = (_chordIntervalSec - 0.5).clamp(0.5, 10.0);
                      });
                      if (_isPlaying) _startPlayback();
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      "${_chordIntervalSec.toStringAsFixed(1)}s",
                      style: const TextStyle(
                        color: Color(0xFFF59E0B),
                        fontWeight: FontWeight.w700,
                        fontFamily: "monospace",
                      ),
                    ),
                  ),
                  _MiniStepBtn(
                    label: "+",
                    onTap: () {
                      setState(() {
                        _chordIntervalSec = (_chordIntervalSec + 0.5).clamp(0.5, 10.0);
                      });
                      if (_isPlaying) _startPlayback();
                    },
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              itemCount: widget.song.lines.length,
              itemBuilder: (_, idx) {
                final line = widget.song.lines[idx];
                final isHighlighted = idx == _activeLineIndex;
                final transposedChords = ChordTransposer.transposeChordLine(
                  line.chords,
                  _transposeSemitones,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (line.section != null && line.section!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 6),
                        child: Text(
                          line.section!,
                          style: const TextStyle(
                            color: Color(0xFF8B92A5),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isHighlighted
                            ? const Color(0xFF1A1D24)
                            : Colors.transparent,
                        border: Border(
                          left: BorderSide(
                            color: isHighlighted
                                ? const Color(0xFFF59E0B)
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (transposedChords != null && transposedChords.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                transposedChords,
                                style: TextStyle(
                                  color: isHighlighted
                                      ? const Color(0xFFF59E0B)
                                      : const Color(0xFF5865F2),
                                  fontSize: widget.settings.fontSize,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: "monospace",
                                ),
                              ),
                            ),
                          if (line.lyric.isNotEmpty)
                            Text(
                              line.lyric,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: widget.settings.fontSize,
                                height: 1.35,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        decoration: const BoxDecoration(
          color: Color(0xFF111318),
          border: Border(
            top: BorderSide(color: Color(0xFF2A2F3A), width: 1),
          ),
        ),
        child: Row(
          children: [
            ElevatedButton.icon(
              onPressed: _togglePlay,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5865F2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 18),
              label: Text(
                _isPlaying ? "Pause" : "Play",
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D24),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF2A2F3A)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _MiniStepBtn(
                      label: "-",
                      onTap: () => setState(() {
                        _scrollSpeed = (_scrollSpeed - 0.2).clamp(0.2, 4.0);
                      }),
                    ),
                    Text(
                      "${_scrollSpeed.toStringAsFixed(1)}x",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontFamily: "monospace",
                        fontSize: 13,
                      ),
                    ),
                    _MiniStepBtn(
                      label: "+",
                      onTap: () => setState(() {
                        _scrollSpeed = (_scrollSpeed + 0.2).clamp(0.2, 4.0);
                      }),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D24),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2A2F3A)),
              ),
              child: Row(
                children: [
                  _MiniStepBtn(
                    label: "-1",
                    onTap: () => setState(() => _transposeSemitones--),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      "Key: $activeKey",
                      style: const TextStyle(
                        color: Color(0xFFF59E0B),
                        fontWeight: FontWeight.w700,
                        fontFamily: "monospace",
                        fontSize: 12,
                      ),
                    ),
                  ),
                  _MiniStepBtn(
                    label: "+1",
                    onTap: () => setState(() => _transposeSemitones++),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStepBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MiniStepBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF111318),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF2A2F3A)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFamily: "monospace",
          ),
        ),
      ),
    );
  }
}
