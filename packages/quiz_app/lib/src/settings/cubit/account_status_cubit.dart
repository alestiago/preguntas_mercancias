import 'dart:async';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';

import '../../shared/state/stream_watching.dart';

/// One watch for the app. A null event confirms restoration has finished
/// without an account, either at startup or after a sign-out.
final class AccountStatusCubit extends Cubit<AsyncState<User>>
    with StreamWatching {
  AccountStatusCubit({required this.authenticationRepository})
    : super(const AsyncLoading()) {
    _watch();
  }

  final AuthenticationRepository authenticationRepository;
  final _requests = LoadGeneration();

  void _watch() {
    listenTo(
      authenticationRepository.watchUser(),
      onData: (user) {
        _requests.invalidate();
        if (user != null) {
          emit(AsyncData(user));
        } else {
          unawaited(_startGuestSession());
        }
      },
      onError: (error) {
        _requests.invalidate();
        emit(AsyncFailure(error));
      },
    );
  }

  Future<void> _startGuestSession() async {
    final request = _requests.start();
    emit(const AsyncLoading());
    try {
      // Only a provider event can establish the new identity.
      await authenticationRepository.signInAnonymously();
    } on AuthenticationException catch (error, stackTrace) {
      if (isClosed || !_requests.isCurrent(request)) return;
      addError(error, stackTrace);
      emit(AsyncFailure(error));
    }
  }

  void retry() {
    if (state is! AsyncFailure) return;
    emit(const AsyncLoading());
    _watch();
  }
}
