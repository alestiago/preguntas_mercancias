import 'package:flutter_test/flutter_test.dart';

/// Closing what is shown over the page.
extension ModalTesting on WidgetTester {
  /// Closes the open bottom sheet or dialog as a user does without a button:
  /// a tap on the scrim, at the top left corner of the screen, then waits
  /// until it is gone.
  Future<void> tapOutsideModal() async {
    await tapAt(const Offset(1, 1));
    await pumpAndSettle();
  }
}
