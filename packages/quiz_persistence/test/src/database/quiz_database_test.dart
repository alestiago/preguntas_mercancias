import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_persistence/src/database/quiz_database.dart';

void main() {
  test('keeps the database name that installed apps already have', () {
    // A different name opens an empty database: users would lose progress.
    expect(QuizDatabase.defaultName, 'pm_persistence');
  });
}
