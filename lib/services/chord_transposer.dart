class ChordTransposer {
  static const List<String> _sharps = [
    "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"
  ];

  static const Map<String, String> _enharmonicToSharp = {
    "Cb": "B",
    "Db": "C#",
    "Eb": "D#",
    "Fb": "E",
    "Gb": "F#",
    "Ab": "G#",
    "Bb": "A#",
    "E#": "F",
    "B#": "C",
  };

  static String transposeNote(String note, int semitones) {
    final normalized = _enharmonicToSharp[note] ?? note;
    final idx = _sharps.indexOf(normalized);
    if (idx == -1) return note;
    final nextIdx = ((idx + semitones) % 12 + 12) % 12;
    return _sharps[nextIdx];
  }

  static String transposeChord(String chord, int semitones) {
    if (semitones == 0 || chord.trim().isEmpty) return chord;
    final parts = chord.split("/");
    final mainTransposed = _transposeSingleChord(parts[0], semitones);
    if (parts.length == 1) return mainTransposed;
    final bassTransposed = transposeNote(parts[1].trim(), semitones);
    return "$mainTransposed/$bassTransposed";
  }

  static String _transposeSingleChord(String chord, int semitones) {
    final match = RegExp(r"^([A-G][#b]?)(.*)$").firstMatch(chord.trim());
    if (match == null) return chord;
    final root = match.group(1)!;
    final suffix = match.group(2)!;
    return "${transposeNote(root, semitones)}$suffix";
  }

  static String? transposeChordLine(String? chordLine, int semitones) {
    if (chordLine == null || chordLine.isEmpty || semitones == 0) return chordLine;
    return chordLine.replaceAllMapped(
      RegExp(r"[A-G][#b]?(?:m|maj|min|dim|aug|sus|add)?[0-9]*(?:/[A-G][#b]?)?"),
      (m) => transposeChord(m.group(0)!, semitones),
    );
  }
}
