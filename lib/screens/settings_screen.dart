import "package:flutter/material.dart";
import "../models/song_model.dart";

class SettingsScreen extends StatefulWidget {
  final AppSettings settings;
  final Future<void> Function(AppSettings updated) onUpdateSettings;
  final Future<void> Function() onClearOffline;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onUpdateSettings,
    required this.onClearOffline,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _current;

  @override
  void initState() {
    super.initState();
    _current = widget.settings;
  }

  Future<void> _apply(AppSettings next) async {
    setState(() => _current = next);
    await widget.onUpdateSettings(next);
  }

  @override
  Widget build(BuildContext context) {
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
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Pengaturan",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "3 Kotak Chord",
            style: TextStyle(
              color: Color(0xFF8B92A5),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D24),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2A2F3A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  value: _current.threeBoxesEnabled,
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF5865F2),
                  title: const Text(
                    "Aktifkan / Nonaktifkan",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  onChanged: (val) =>
                      _apply(_current.copyWith(threeBoxesEnabled: val)),
                ),
                const Divider(height: 1, color: Color(0xFF2A2F3A)),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Mode Pergantian Chord",
                        style: TextStyle(color: Color(0xFFD0D5E2), fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ModeSegment(
                              label: "Sinkron Scroll",
                              selected: _current.chordMode == "scroll",
                              onTap: () =>
                                  _apply(_current.copyWith(chordMode: "scroll")),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ModeSegment(
                              label: "Auto Timer",
                              selected: _current.chordMode == "timer",
                              onTap: () =>
                                  _apply(_current.copyWith(chordMode: "timer")),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Auto-Scroll & Tampilan",
            style: TextStyle(
              color: Color(0xFF8B92A5),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D24),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2A2F3A)),
            ),
            child: Column(
              children: [
                _StepperRow(
                  title: "Kecepatan Default",
                  valueText: "${_current.defaultScrollSpeed.toStringAsFixed(1)}x",
                  onMinus: () => _apply(_current.copyWith(
                    defaultScrollSpeed:
                        (_current.defaultScrollSpeed - 0.2).clamp(0.2, 4.0),
                  )),
                  onPlus: () => _apply(_current.copyWith(
                    defaultScrollSpeed:
                        (_current.defaultScrollSpeed + 0.2).clamp(0.2, 4.0),
                  )),
                ),
                const Divider(height: 1, color: Color(0xFF2A2F3A)),
                _StepperRow(
                  title: "Interval Timer Default",
                  valueText: "${_current.defaultTimerSec.toStringAsFixed(1)}s",
                  onMinus: () => _apply(_current.copyWith(
                    defaultTimerSec:
                        (_current.defaultTimerSec - 0.5).clamp(0.5, 10.0),
                  )),
                  onPlus: () => _apply(_current.copyWith(
                    defaultTimerSec:
                        (_current.defaultTimerSec + 0.5).clamp(0.5, 10.0),
                  )),
                ),
                const Divider(height: 1, color: Color(0xFF2A2F3A)),
                _StepperRow(
                  title: "Ukuran Font Lirik",
                  valueText: "${_current.fontSize.toInt()}px",
                  onMinus: () => _apply(_current.copyWith(
                    fontSize: (_current.fontSize - 2).clamp(14.0, 32.0),
                  )),
                  onPlus: () => _apply(_current.copyWith(
                    fontSize: (_current.fontSize + 2).clamp(14.0, 32.0),
                  )),
                ),
                const Divider(height: 1, color: Color(0xFF2A2F3A)),
                SwitchListTile(
                  value: _current.keepScreenAwake,
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF5865F2),
                  title: const Text(
                    "Layar Tetap Menyala",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  onChanged: (val) =>
                      _apply(_current.copyWith(keepScreenAwake: val)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Penyimpanan & Tentang",
            style: TextStyle(
              color: Color(0xFF8B92A5),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D24),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2A2F3A)),
            ),
            child: ListTile(
              onTap: widget.onClearOffline,
              title: const Text(
                "Hapus Data Offline",
                style: TextStyle(
                  color: Color(0xFFF87171),
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(Icons.delete_outline, color: Color(0xFFF87171)),
            ),
          ),
          const SizedBox(height: 28),
          const Center(
            child: Column(
              children: [
                Text(
                  "ChordPro — Dibuat oleh Isan",
                  style: TextStyle(color: Color(0xFFD0D5E2), fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  "v2.4.0",
                  style: TextStyle(
                    color: Color(0xFF8B92A5),
                    fontSize: 12,
                    fontFamily: "monospace",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSegment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF5865F2) : const Color(0xFF111318),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected ? const Color(0xFF5865F2) : const Color(0xFF2A2F3A),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF8B92A5),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final String title;
  final String valueText;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _StepperRow({
    required this.title,
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: onMinus,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF111318),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: const Color(0xFF2A2F3A)),
              ),
              child: const Icon(Icons.remove, color: Colors.white, size: 18),
            ),
          ),
          SizedBox(
            width: 66,
            child: Text(
              valueText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFF59E0B),
                fontWeight: FontWeight.w700,
                fontFamily: "monospace",
                fontSize: 14,
              ),
            ),
          ),
          GestureDetector(
            onTap: onPlus,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF111318),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: const Color(0xFF2A2F3A)),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
