import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';
import 'package:flutter_test/flutter_test.dart';

/// Where screenshots go. Set by `tool/screenshots.sh`; screenshot tests are
/// skipped without it.
const screenshotDirectoryVariable = 'SCREENSHOT_DIRECTORY';

/// The directory of [screenshotDirectoryVariable], or null outside a
/// screenshot run.
String? get screenshotDirectory =>
    Platform.environment[screenshotDirectoryVariable];

/// Declares a test that takes screenshots. Skipped unless a screenshot run set
/// [screenshotDirectoryVariable].
@isTest
void screenshotTest(String description, WidgetTesterCallback callback) {
  testWidgets(description, callback, skip: screenshotDirectory == null);
}

/// Saves the screen as `<name>.png`, or compares it with the saved one when the
/// run doesn't update screenshots.
///
/// Waits for animations to finish first, but at most [settle], and decodes
/// the images on screen, which tests otherwise leave blank.
Future<void> takeScreenshot(
  WidgetTester tester,
  String name, {
  Duration settle = const Duration(milliseconds: 600),
}) async {
  final directory = screenshotDirectory;
  if (directory == null) {
    throw StateError('$screenshotDirectoryVariable is not set.');
  }
  await tester.pump(settle);
  await decodeImages(tester);
  await expectLater(
    find.byWidgetPredicate((widget) => widget is WidgetsApp).first,
    matchesGoldenFile('$directory/$name.png'),
  );
}

/// Decodes every [Image] on screen, then redraws.
///
/// Image providers load with real I/O, which the fake async of widget tests
/// never waits for, so screenshots would show them blank.
Future<void> decodeImages(WidgetTester tester) async {
  final images = find.byType(Image, skipOffstage: false).evaluate().toList();
  if (images.isEmpty) {
    return;
  }
  await tester.runAsync(() async {
    for (final element in images) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
}
