import 'package:flutter/widgets.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';

/// What a glossary term means: its name, its definition and, when it has one,
/// its source, which opens in the browser when it has a link.
class GlossaryTermSheet extends StatelessWidget {
  const GlossaryTermSheet({super.key, required this.term});

  final GlossaryTerm term;

  /// Shows [term] in a bottom sheet. Completes when the sheet closes.
  static Future<void> show(BuildContext context, GlossaryTerm term) {
    return AppSheet.show<void>(
      context,
      builder: (context) => GlossaryTermSheet(term: term),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            term.term,
            style: theme.typography.heading.copyWith(
              color: theme.colors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          Text(
            term.definition,
            style: theme.typography.bodyLarge.copyWith(
              color: theme.colors.onSurface,
            ),
          ),
          if (term.source case final source?) ...[
            const SizedBox(height: AppSpacing.space16),
            _Source(source: source, url: term.sourceUrl),
          ],
        ],
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const _Source({required this.source, required this.url});

  final String source;
  final Uri? url;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final text = AppLocalizations.of(context).glossaryTermSource(source);
    final url = this.url;
    final style = theme.typography.body.copyWith(
      color: theme.colors.onSurfaceMuted,
    );

    if (url == null) {
      return Text(text, style: style);
    }
    return Semantics(
      link: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _open(url),
          child: Text(
            '$text ↗',
            style: style.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: theme.colors.onSurfaceMuted,
            ),
          ),
        ),
      ),
    );
  }

  /// A link that can't open, offline or without a browser, does nothing: the
  /// definition is already on screen.
  static Future<void> _open(Uri url) async {
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Object {
      // Nothing to do.
    }
  }
}
