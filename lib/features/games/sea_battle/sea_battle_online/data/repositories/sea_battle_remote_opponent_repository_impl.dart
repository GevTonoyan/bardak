import 'dart:async';

import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/board_coordinate.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/fleet_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_board_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/exceptions/sea_battle_opponent_exception.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/repositories/sea_battle_opponent_repository.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/data/data_sources/sea_battle_remote_opponent_data_source.dart';
import 'package:firebase_core/firebase_core.dart';

/// The opponent played by a friend on another phone, through the room
/// with [_code]. One per battle: it counts the shots, which both phones
/// number the same way since only one shot is ever in flight.
class SeaBattleRemoteOpponentRepositoryImpl
    implements SeaBattleOpponentRepository {
  SeaBattleRemoteOpponentRepositoryImpl({
    required this._code,
    required this._playerFleet,
    required this._remoteDataSource,
  });

  final String _code;

  /// This player's fleet, shown to the opponent once the battle is over.
  final FleetEntity _playerFleet;

  final SeaBattleRemoteOpponentDataSource _remoteDataSource;

  /// Shots fired so far by both players: the number of the next one.
  int _shotCount = 0;

  /// This player's ships sunk so far; the last one ends the battle.
  int _playerShipsSunk = 0;

  // The count moves on only once a shot is through, so both phones keep
  // numbering the shots the same way.

  @override
  Future<ShotEntity> answerPlayerShot(BoardCoordinate cell) => _guard(() async {
    final index = _shotCount;
    await _remoteDataSource.fireShot(_code, index, cell);
    final (result, sunkShip) = await _remoteDataSource.getShotAnswer(
      _code,
      index,
    );
    _shotCount++;
    return ShotEntity(
      shooter: .player,
      cell: cell,
      result: result,
      sunkShip: sunkShip,
    );
  });

  /// The opponent aims on their own phone, so [playerBoard] is not needed.
  @override
  Future<BoardCoordinate> getOpponentShot(SeaBattleBoardEntity playerBoard) =>
      _guard(() => _remoteDataSource.getOpponentShot(_code, _shotCount));

  @override
  Future<void> reportOpponentShot(ShotEntity shot) => _guard(() async {
    final shipsSunk = _playerShipsSunk + (shot.result == .sunk ? 1 : 0);
    await _remoteDataSource.answerShot(
      _code,
      _shotCount,
      result: shot.result,
      sunkShip: shot.sunkShip,
      isFleetSunk: shipsSunk == FleetEntity.shipCount,
    );
    _playerShipsSunk = shipsSunk;
    _shotCount++;
  });

  @override
  Future<FleetEntity> getOpponentFleet() => _guard(() async {
    await _remoteDataSource.revealFleet(_code, _playerFleet);
    return _remoteDataSource.getOpponentFleet(_code);
  });

  @override
  Stream<void> watchOpponentLeft() => _remoteDataSource
      .watchOpponentLeft(_code)
      .transform(
        StreamTransformer.fromHandlers(
          // The room vanishing after this player was away is their own
          // lost connection, not the opponent leaving.
          handleData: (_, sink) {
            if (_remoteDataSource.hasPlayerBeenPresent) {
              sink.add(null);
            } else {
              sink.addError(
                _opponentGone('The room is gone after the player was away'),
                StackTrace.current,
              );
            }
          },
          // Errors, unlike exceptions, are bugs: they pass on unchanged.
          handleError: (error, stackTrace, sink) => sink.addError(
            error is Exception ? _toOpponentException(error) : error,
            stackTrace,
          ),
        ),
      );

  @override
  Future<void> leaveBattle() => _guard(
    () => _remoteDataSource.leaveBattle(_code),
  );

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception catch (error, stackTrace) {
      Error.throwWithStackTrace(_toOpponentException(error), stackTrace);
    }
  }

  /// The room's rules refuse everything once it is deleted, and a wait
  /// times out when the opponent has gone quiet: either way the opponent
  /// seems gone. Anything else means the server could not be reached.
  SeaBattleOpponentException _toOpponentException(Exception error) =>
      switch (error) {
        SeaBattleOpponentException() => error,
        FirebaseException(code: _permissionDenied) ||
        TimeoutException() => _opponentGone(error),
        _ => SeaBattleOpponentException(.connection, cause: error),
      };

  /// An opponent who seems gone, because of [cause], left — unless this
  /// player was away lately. Then the opponent's phone may have given up
  /// on this player instead, and claimed the win; counting it as the
  /// opponent leaving would hand both players the victory.
  SeaBattleOpponentException _opponentGone(Object cause) =>
      SeaBattleOpponentException(
        _remoteDataSource.hasPlayerBeenPresent ? .left : .connection,
        cause: cause,
      );

  static const _permissionDenied = 'permission-denied';
}
