/// Reads text made of records with one labelled field per line, the format of
/// a bank's sources:
///
/// ```text
/// COD: ENF23-001
/// PREGUNTA: The first line of the field,
/// and a line that continues it.
/// A: …
/// ```
///
/// A record starts at each [startLabel]. A line that starts with none of
/// [labels] continues the previous field, on a new line (or as its first line,
/// if the label had no value). Blank lines and lines starting with `#` are
/// skipped, and values are trimmed.
///
/// Throws a [FormatException] for a line before any field, or for a field
/// repeated within one record.
List<Map<String, String>> readLabeledRecords(
  String source, {
  required List<String> labels,
  required String startLabel,
}) {
  assert(labels.contains(startLabel));
  final fieldPattern = RegExp(
    '^(${labels.map(RegExp.escape).join('|')}):\\s*(.*)\$',
  );
  final records = <Map<String, String>>[];
  var record = <String, String>{};
  String? label;

  for (final line in readContentLines(source)) {
    final match = fieldPattern.firstMatch(line);
    if (match == null) {
      if (label == null) {
        throw FormatException('Unexpected line without a field label: $line');
      }
      final value = record[label]!;
      record[label] = value.isEmpty ? line : '$value\n$line';
      continue;
    }

    label = match.group(1)!;
    if (label == startLabel && record.isNotEmpty) {
      records.add(record);
      record = <String, String>{};
    }
    if (record.containsKey(label)) {
      throw FormatException(
        'Repeated field $label in the record of $startLabel: '
        '${record[startLabel]}',
      );
    }
    record[label] = match.group(2)!.trim();
  }

  if (record.isNotEmpty) {
    records.add(record);
  }
  return records;
}

/// The lines of [source] that say something, trimmed: without blank lines and
/// without comments (lines starting with `#`).
Iterable<String> readContentLines(String source) sync* {
  for (final rawLine in source.split('\n')) {
    final line = rawLine.trim();
    if (line.isNotEmpty && !line.startsWith('#')) {
      yield line;
    }
  }
}
