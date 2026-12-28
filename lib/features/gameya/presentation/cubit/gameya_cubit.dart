import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/gameya.dart';
import '../../domain/repositories/gameya_repository.dart';

class GameyaState extends Equatable {
  const GameyaState({this.gameyas, this.failure});

  /// Newest first; `null` until loaded.
  final List<Gameya>? gameyas;

  /// The last change that could not be saved.
  final Failure? failure;

  Gameya? byId(String id) {
    for (final gameya in gameyas ?? const <Gameya>[]) {
      if (gameya.id == id) return gameya;
    }
    return null;
  }

  @override
  List<Object?> get props => [gameyas, failure];
}

/// The gam'eya list and the details of one (024).
@injectable
class GameyaCubit extends Cubit<GameyaState> {
  GameyaCubit(this._repository) : super(const GameyaState());

  final GameyaRepository _repository;
  StreamSubscription<List<Gameya>>? _subscription;

  void subscribe() {
    _subscription ??= _repository.watchAll().listen(
      (gameyas) => emit(GameyaState(gameyas: gameyas)),
    );
  }

  Future<void> setPaid(Gameya gameya, int turn, {required bool paid}) =>
      _run(_repository.setPaid(gameya.id, turn, paid: paid));

  Future<bool> delete(Gameya gameya) => _run(_repository.delete(gameya.id));

  Future<bool> _run(Future<Either<Failure, Unit>> change) async {
    final failure = (await change).getLeft().toNullable();
    if (!isClosed) {
      emit(GameyaState(gameyas: state.gameyas, failure: failure));
    }
    return failure == null;
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
