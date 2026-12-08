import 'package:json_schema_builder/json_schema_builder.dart';

// What the JSON codecs share: at the ingestion boundary, every way input can
// be wrong is a FormatException. Not exported.

/// Throws a [FormatException] listing every way [json] breaks [schema].
Future<void> throwIfInvalid(Schema schema, Map<String, Object?> json) async {
  final errors = await schema.validate(json);
  if (errors.isNotEmpty) {
    throw FormatException(
      errors.map((error) => error.toErrorString()).join('\n'),
    );
  }
}

/// Runs [build], turning the [ArgumentError] of a domain constructor into a
/// [FormatException]. For the invariants a schema can't express, such as
/// ranges that must fall inside a text.
T withFormatExceptions<T>(T Function() build) {
  try {
    return build();
  } on ArgumentError catch (error) {
    throw FormatException('${error.message} (${error.name})');
  }
}
