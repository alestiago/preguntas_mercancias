import '../text/spanish_text.dart';

/// An answer that is only a quantity, like "15 días", "3,5 toneladas" or
/// "Cinco fases".
final class NumericOption {
  const NumericOption({required this.value, required this.unit});

  final double value;

  /// The words after the number, folded, or empty when there are none.
  final String unit;

  @override
  String toString() => unit.isEmpty ? '$value' : '$value $unit';
}

const _numberWords = {
  'cero': 0, 'un': 1, 'uno': 1, 'una': 1, 'dos': 2, 'tres': 3, 'cuatro': 4, //
  'cinco': 5, 'seis': 6, 'siete': 7, 'ocho': 8, 'nueve': 9, 'diez': 10,
  'once': 11, 'doce': 12, 'trece': 13, 'catorce': 14, 'quince': 15,
  'dieciseis': 16, 'diecisiete': 17, 'dieciocho': 18, 'diecinueve': 19,
  'veinte': 20, 'veinticuatro': 24, 'treinta': 30, 'cuarenta': 40,
  'cincuenta': 50, 'sesenta': 60, 'setenta': 70, 'ochenta': 80,
  'noventa': 90, 'cien': 100, 'doscientos': 200, 'trescientos': 300,
  'quinientos': 500, 'mil': 1000,
};

final _numericPattern = RegExp(
  r'^(?:en un |en una |de |en |a |el |la |los |las |hasta |durante |unos |unas |un |una )?'
  r'(\d{1,3}(?:\.\d{3})+|\d+(?:[.,]\d+)?|[a-z]+)\s*'
  r'(%|€|[a-zñ]+(?:\s[a-zñ]+){0,2})?\s*\.?$',
);

/// The quantity that [answerText] is, or null if it says anything more than
/// a number and up to three words of unit.
NumericOption? numericOptionOf(String answerText) {
  final match = _numericPattern.firstMatch(foldText(answerText).trim());
  if (match == null) {
    return null;
  }
  final number = match[1]!;
  final value = _parseNumber(number);
  if (value == null) {
    return null;
  }
  return NumericOption(value: value, unit: (match[2] ?? '').trim());
}

double? _parseNumber(String number) {
  if (_numberWords[number] case final value?) {
    return value.toDouble();
  }
  // "1.000" groups thousands; "3,5" and "3.5" are decimals.
  if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(number)) {
    return double.tryParse(number.replaceAll('.', ''));
  }
  return double.tryParse(number.replaceAll(',', '.'));
}

/// The answers of a question when every one is a quantity in the same unit
/// and no two are equal, so they can be ranked; otherwise null.
List<NumericOption>? rankableNumericOptions(Iterable<String> answerTexts) {
  final options = <NumericOption>[];
  for (final text in answerTexts) {
    final option = numericOptionOf(text);
    if (option == null) {
      return null;
    }
    options.add(option);
  }
  final units = {for (final option in options) _singular(option.unit)};
  final values = {for (final option in options) option.value};
  if (units.length != 1 || values.length != options.length) {
    return null;
  }
  return options;
}

// "días" and "día" are the same unit.
String _singular(String unit) {
  if (unit.endsWith('es') && unit.length > 4) {
    return unit.substring(0, unit.length - 2);
  }
  if (unit.endsWith('s')) {
    return unit.substring(0, unit.length - 1);
  }
  return unit;
}

/// A quantity mentioned inside a longer text, with the unit it counts.
final class Quantity {
  const Quantity({required this.number, required this.unit});

  /// As written, so "3,5" stays "3,5".
  final String number;

  /// Folded and singular, like "dia" or "tonelada".
  final String unit;

  /// How a person writes it, like "15 días" or "3,5 toneladas".
  String get label {
    if (unit == '%') {
      return '$number %';
    }
    final one = number == '1';
    final (singular, plural) = _unitNames[unit] ?? (unit, unit);
    return '$number ${one ? singular : plural}';
  }

  @override
  bool operator ==(Object other) =>
      other is Quantity && other.number == number && other.unit == unit;

  @override
  int get hashCode => Object.hash(number, unit);
}

const _units = {
  '%': '%', 'por ciento': '%', 'euros': 'euro', 'euro': 'euro', '€': 'euro', //
  'dias': 'dia', 'dia': 'dia', 'meses': 'mes', 'mes': 'mes', 'anos': 'ano',
  'ano': 'ano', 'horas': 'hora', 'hora': 'hora', 'minutos': 'minuto',
  'minuto': 'minuto', 'semanas': 'semana', 'semana': 'semana',
  'kilometros': 'km', 'km': 'km', 'toneladas': 'tonelada',
  'tonelada': 'tonelada', 't': 'tonelada', 'kilogramos': 'kg', 'kg': 'kg',
  'kilos': 'kg', 'metros': 'm', 'metro': 'm', 'm': 'm', 'centimetros': 'cm',
  'cm': 'cm', 'milimetros': 'mm', 'mm': 'mm', 'litros': 'litro',
  'litro': 'litro', 'km/h': 'km/h', 'mg': 'mg', 'ml': 'ml',
  'grados': 'grado', 'ºc': 'grado', 'mmhg': 'mmHg', 'latidos': 'latido',
  'respiraciones': 'respiracion', 'plazas': 'plaza', 'vehiculos': 'vehiculo',
  'trabajadores': 'trabajador', 'puntos': 'punto', 'semestres': 'semestre',
  'trimestres': 'trimestre', 'mensualidades': 'mensualidad',
};

// Readable names of the units in _units, singular and plural.
const _unitNames = {
  'euro': ('euro', 'euros'), 'dia': ('día', 'días'), 'mes': ('mes', 'meses'), //
  'ano': ('año', 'años'), 'hora': ('hora', 'horas'),
  'minuto': ('minuto', 'minutos'), 'semana': ('semana', 'semanas'),
  'tonelada': ('tonelada', 'toneladas'), 'litro': ('litro', 'litros'),
  'grado': ('grado', 'grados'), 'latido': ('latido', 'latidos'),
  'respiracion': ('respiración', 'respiraciones'),
  'plaza': ('plaza', 'plazas'), 'vehiculo': ('vehículo', 'vehículos'),
  'trabajador': ('trabajador', 'trabajadores'), 'punto': ('punto', 'puntos'),
  'semestre': ('semestre', 'semestres'),
  'trimestre': ('trimestre', 'trimestres'),
  'mensualidad': ('mensualidad', 'mensualidades'),
};

final _quantityPattern = RegExp(
  r'(?<![\d.,])(\d{1,3}(?:\.\d{3})+|\d+(?:,\d+)?)\s*'
  '(${(_units.keys.toList()..sort((a, b) => b.length - a.length)).map(RegExp.escape).join('|')})'
  r'(?![a-zñ])',
);

/// The quantities with a unit in [text], like "15 días" or "3,5 toneladas".
/// Bare numbers are left out: most are article numbers or years.
List<Quantity> quantitiesIn(String text) => [
  for (final match in _quantityPattern.allMatches(foldText(text)))
    Quantity(number: match[1]!, unit: _units[match[2]!]!),
];
