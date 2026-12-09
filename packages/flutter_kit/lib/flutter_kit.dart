/// Generic Flutter utilities with no knowledge of quizzes or of the design
/// system.
///
/// It also re-exports `flutter_markdown_plus` (`MarkdownBody`,
/// `MarkdownStyleSheet`, ...). Other packages render markdown through this
/// library and never depend on `flutter_markdown_plus` themselves.
library;

export 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

export 'src/large_text.dart';
export 'src/localized.dart';
