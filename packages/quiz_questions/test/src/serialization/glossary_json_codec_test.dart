import 'package:quiz_questions/question_ingestion.dart';
import 'package:test/test.dart';

Map<String, Object?> _validJson() => {
  'terms': [
    {
      'id': 'epoc',
      'term': 'EPOC',
      'aliases': ['enfermedad pulmonar obstructiva crónica'],
      'definition': 'Enfermedad pulmonar obstructiva crónica.',
      'source': 'GOLD 2023',
      'sourceUrl': 'https://goldcopd.org',
    },
    {'id': 'vih', 'term': 'VIH', 'definition': 'Virus.'},
  ],
};

void main() {
  test('decodes and encodes a valid glossary', () async {
    final glossary = await GlossaryJsonCodec.decode(_validJson());

    expect(
      glossary.termOf('epoc')?.sourceUrl,
      Uri.parse('https://goldcopd.org'),
    );
    expect(glossary.termOf('vih')?.source, isNull);
    expect(glossary.termOf('epoc')?.aliases, [
      'enfermedad pulmonar obstructiva crónica',
    ]);
    expect(glossary.termOf('vih')?.aliases, isEmpty);
    expect(GlossaryJsonCodec.encode(glossary), _validJson());
  });

  test('rejects malformed glossaries', () async {
    Map<String, Object?> withTerm(Map<String, Object?> term) => {
      'terms': [term],
    };

    for (final json in <Object?>[
      [],
      <String, Object?>{},
      withTerm({'id': 'epoc', 'term': 'EPOC'}),
      withTerm({'id': 'epoc', 'term': 'EPOC', 'definition': ' '}),
      withTerm({
        'id': 'epoc',
        'term': 'EPOC',
        'definition': 'Definición.',
        'aliases': [' '],
      }),
      withTerm({
        'id': 'epoc',
        'term': 'EPOC',
        'definition': 'Definición.',
        'aliases': ['EPOC'],
      }),
      withTerm({
        'id': 'epoc',
        'term': 'EPOC',
        'definition': 'Definición.',
        'source': 'GOLD',
        'sourceUrl': 'http://goldcopd.org',
      }),
      withTerm({
        'id': 'epoc',
        'term': 'EPOC',
        'definition': 'Definición.',
        'sourceUrl': 'https://goldcopd.org',
      }),
      {
        'terms': [
          {'id': 'epoc', 'term': 'EPOC', 'definition': 'Uno.'},
          {'id': 'epoc', 'term': 'EPOC', 'definition': 'Dos.'},
        ],
      },
    ]) {
      await expectLater(
        GlossaryJsonCodec.decode(json),
        throwsFormatException,
        reason: '$json',
      );
    }
  });
}
