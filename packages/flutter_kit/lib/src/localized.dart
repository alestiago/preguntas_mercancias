import 'package:flutter/widgets.dart';

/// A value that comes from the app's localizations, such as a string of an
/// ARB file, so it can only be read under `Localizations`.
///
/// ```dart
/// final Localized<String> title = (context) => MyLocalizations.of(context).title;
/// ```
typedef Localized<T> = T Function(BuildContext context);
