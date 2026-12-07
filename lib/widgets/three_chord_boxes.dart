import "package:flutter/material.dart";

class ThreeChordBoxes extends StatelessWidget {
  final String previousChord;
  final String currentChord;
  final String nextChord;
  final String modeLabel;

  const ThreeChordBoxes({
    super.key,
    required this.previousChord,
    required this.currentChord,
    required this.nextChord,
    required this.modeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF111318),
        border: Border(
          bottom: BorderSide(color: Color(0xFF2A2F3A), width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 2,
            child: _SideChordBox(
              label: "SEBELUMNYA",
              chord: previousChord.isEmpty ? "-" : previousChord,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: _ActiveChordBox(
              label: "SEDANG MAIN",
              chord: currentChord.isEmpty ? "-" : currentChord,
              modeLabel: modeLabel,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _SideChordBox(
              label: "BERIKUTNYA",
              chord: nextChord.isEmpty ? "-" : nextChord,
            ),
          ),
        ],
      ),
    );
  }
}

class _SideChordBox extends StatelessWidget {
  final String label;
  final String chord;

  const _SideChordBox({
    required this.label,
    required this.chord,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2A2F3A), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF8B92A5),
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            chord,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFD0D5E2),
              fontSize: 17,
              fontWeight: FontWeight.w700,
              fontFamily: "monospace",
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveChordBox extends StatelessWidget {
  final String label;
  final String chord;
  final String modeLabel;

  const _ActiveChordBox({
    required this.label,
    required this.chord,
    required this.modeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      constraints: const BoxConstraints(minHeight: 94),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1F232D),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "• $modeLabel",
                style: const TextStyle(
                  color: Color(0xFF8B92A5),
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            chord,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFF59E0B),
              fontSize: 30,
              fontWeight: FontWeight.w800,
              fontFamily: "monospace",
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
