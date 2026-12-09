import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../bloc/practice_bloc.dart';
import '../session/practice_question_policy.dart';
import 'session_question_status_badge.dart';

class QuestionNavigationDrawer extends StatefulWidget {
  /// Finds the tile of question [number] (from 1) in tests.
  static ValueKey<String> tileKey(int number) =>
      ValueKey('question-navigation-tile-$number');

  const QuestionNavigationDrawer({
    super.key,
    required this.state,
    required this.onQuestionSelected,
  });

  final PracticeLoaded state;
  final ValueChanged<int> onQuestionSelected;

  @override
  State<QuestionNavigationDrawer> createState() =>
      _QuestionNavigationDrawerState();
}

class _QuestionNavigationDrawerState extends State<QuestionNavigationDrawer> {
  late final ScrollController _scrollController;
  late List<GlobalKey> _tileKeys;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _tileKeys = _tileKeysFor(widget.state.questions.length);
    _scheduleCurrentTileScroll();
  }

  @override
  void didUpdateWidget(QuestionNavigationDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.questions.length != widget.state.questions.length) {
      _tileKeys = _tileKeysFor(widget.state.questions.length);
    }

    if (oldWidget.state.currentIndex != widget.state.currentIndex ||
        oldWidget.state.questions.length != widget.state.questions.length) {
      _scheduleCurrentTileScroll();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<GlobalKey> _tileKeysFor(int count) {
    return List<GlobalKey>.generate(count, (_) => GlobalKey());
  }

  void _scheduleCurrentTileScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.state.questions.isEmpty) {
        return;
      }

      final currentTileContext =
          _tileKeys[widget.state.currentIndex].currentContext;
      if (currentTileContext == null) {
        return;
      }

      Scrollable.ensureVisible(currentTileContext, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Drawer(
      width: MediaQuery.sizeOf(context).width.clamp(320, 420).toDouble(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppLayout.pageHorizontalInset,
                AppSpacing.space8,
                AppSpacing.space8,
                AppSpacing.space8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.questionNavigationTitle,
                      style: UiKitTheme.of(context).typography.heading,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: l10n.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    for (
                      var index = 0;
                      index < widget.state.questions.length;
                      index += 1
                    ) ...[
                      KeyedSubtree(
                        key: _tileKeys[index],
                        child: _QuestionNavigationTile(
                          question: widget.state.questions[index],
                          number: index + 1,
                          status: widget.state.sessionStatusFor(
                            widget.state.questions[index],
                          ),
                          isCurrent: index == widget.state.currentIndex,
                          showsResult:
                              widget.state.configuration.showsAnswerResults,
                          onTap: () => widget.onQuestionSelected(index),
                        ),
                      ),
                      if (index < widget.state.questions.length - 1)
                        const Divider(height: 1, indent: 66),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionNavigationTile extends StatelessWidget {
  const _QuestionNavigationTile({
    required this.question,
    required this.number,
    required this.status,
    required this.isCurrent,
    required this.showsResult,
    required this.onTap,
  });

  final Question question;
  final int number;
  final SessionQuestionStatus status;
  final bool isCurrent;
  final bool showsResult;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: isCurrent ? colors.accentContainer : Colors.transparent,
      child: InkWell(
        key: QuestionNavigationDrawer.tileKey(number),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.pageHorizontalInset,
            vertical: AppSpacing.space12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SessionQuestionStatusBadge.navigation(
                status: status,
                showsResult: showsResult,
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.questionNavigationQuestion(number)} · ${question.code}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.code.copyWith(
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      question.prompt,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isCurrent ? Icons.location_on : Icons.chevron_right,
                color: isCurrent ? colors.accent : colors.onSurfaceMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
