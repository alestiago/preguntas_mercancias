/// Returns [value], or throws an [ArgumentError] naming [name] if it is empty
/// or only whitespace. Like [ArgumentError.checkNotNull], for text that must
/// say something.
String checkNotBlank(String value, String name) {
  if (value.trim().isEmpty) {
    throw ArgumentError.value(value, name, 'Must not be blank.');
  }
  return value;
}
