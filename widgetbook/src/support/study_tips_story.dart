import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';

import 'callback_notification.dart';

/// Every tip of one app, one page each: swipe, or tap the button to go to the
/// next one. A label names the tip on screen, for reviewing them one by one.
class StudyTipsStory extends StatefulWidget {
  const StudyTipsStory({
    super.key,
    required this.appLocalizations,
    required this.studyTips,
  });

  /// The app's own localizations, which hold its tips' text. Widgetbook has
  /// only the shared ones.
  final List<LocalizationsDelegate<Object?>> appLocalizations;

  /// The app's `QuizAppConfiguration.studyTips`.
  final List<StudyTip> Function(BuildContext context) studyTips;

  @override
  State<StudyTipsStory> createState() => _StudyTipsStoryState();
}

class _StudyTipsStoryState extends State<StudyTipsStory> {
  final _pageController = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      delegates: widget.appLocalizations,
      child: Builder(
        builder: (context) {
          final tips = widget.studyTips(context);
          return Stack(
            children: [
              PageView(
                controller: _pageController,
                // Swipe with a mouse or trackpad too, as on the web.
                scrollBehavior: ScrollConfiguration.of(context)
                    .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                onPageChanged: (index) => setState(() => _index = index),
                children: [
                  for (final (index, tip) in tips.indexed)
                    StudyTipView(
                      tip: tip,
                      onDismissed: () => index == tips.length - 1
                          ? showCallbackNotification(context, 'onDismissed')
                          : _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            ),
                    ),
                ],
              ),
              Positioned(
                top: 8,
                right: 8,
                child: SafeArea(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        '${_index + 1}/${tips.length} · ${tips[_index].id}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
