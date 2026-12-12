/// Generic pure Dart utilities: asynchronous state, a cache for successful
/// futures, closed number ranges, a guard against stale asynchronous results,
/// list pages, text cut into ranges, watched values and argument checks.
/// It re-exports `rxdart` for stream operators, such as `Rx.combineLatest2`.
library;

export 'package:rxdart/rxdart.dart';

export 'src/async_state.dart';
export 'src/cache_successful_future.dart';
export 'src/check_not_blank.dart';
export 'src/closed_range.dart';
export 'src/list_page.dart';
export 'src/load_generation.dart';
export 'src/segmented_text.dart';
export 'src/watched_value.dart';
