import 'package:equatable/equatable.dart';

import 'exam_result_record.dart';

/// A newest-first, bounded prefix of the saved exam results.
final class ExamResultHistoryPage extends Equatable {
  ExamResultHistoryPage({
    required Iterable<ExamResultRecord> results,
    required this.hasMore,
  }) : results = List.unmodifiable(results);

  final List<ExamResultRecord> results;
  final bool hasMore;

  @override
  List<Object?> get props => [results, hasMore];
}
