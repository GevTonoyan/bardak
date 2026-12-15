import 'dart:async';
import 'dart:math';

import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/logging/app_logger.dart';
import 'package:bardak/core/logging/console_logger.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/board_coordinate.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/fleet_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_board_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/ship_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/exceptions/sea_battle_opponent_exception.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/repositories/sea_battle_opponent_repository.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/fire_at_opponent_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/get_opponent_fleet_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/get_opponent_shot_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/get_random_shot_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/leave_sea_battle_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/report_opponent_shot_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/start_sea_battle_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/watch_opponent_left_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/bloc/sea_battle_game_bloc.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/bloc/sea_battle_game_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStartSeaBattleUseCase extends Mock
    implements StartSeaBattleUseCase {}

class _MockGetRandomShotUseCase extends Mock implements GetRandomShotUseCase {}

/// An opponent with a known fleet that fires at the given shots in order,
/// then waits until the battle is left, as a deleted room ends the wait
/// online.
class _FakeOpponent implements SeaBattleOpponentRepository {
  _FakeOpponent({required this.fleet, List<BoardCoordinate> shots = const []})
    : _shots = [...shots],
      _board = SeaBattleBoardEntity(fleet: fleet);

  final FleetEntity fleet;
  final List<BoardCoordinate> _shots;
  SeaBattleBoardEntity _board;

  final reported = <ShotEntity>[];
  final seenBoards = <SeaBattleBoardEntity>[];
  int fleetRequests = 0;

  /// How many shots had been reported when the fleet was first asked for.
  int? reportedBeforeReveal;

  /// Thrown at the player's next shot, when set.
  SeaBattleOpponentException? failure;

  /// Thrown when the fleet is asked for, when set.
  SeaBattleOpponentException? revealFailure;

  final left = StreamController<void>.broadcast();
  int leaveCount = 0;
  // Not an unhandled error when nobody was waiting for a shot.
  final _noMoreShots = Completer<BoardCoordinate>()..future.ignore();

  @override
  Future<ShotEntity> answerPlayerShot(BoardCoordinate cell) async {
    if (failure case final failure?) throw failure;
    final (result, sunkShip) = _board.answer(cell);
    _board = _board.record(cell, result, sunkShip: sunkShip);
    return ShotEntity(
      shooter: .player,
      cell: cell,
      result: result,
      sunkShip: sunkShip,
    );
  }

  @override
  Future<BoardCoordinate> getOpponentShot(
    SeaBattleBoardEntity playerBoard,
  ) async {
    seenBoards.add(playerBoard);
    if (_shots.isEmpty) return _noMoreShots.future;
    return _shots.removeAt(0);
  }

  @override
  Future<void> reportOpponentShot(ShotEntity shot) async => reported.add(shot);

  @override
  Future<FleetEntity> getOpponentFleet() async {
    reportedBeforeReveal ??= reported.length;
    fleetRequests++;
    if (revealFailure case final failure?) throw failure;
    return fleet;
  }

  @override
  Stream<void> watchOpponentLeft() => left.stream;

  @override
  Future<void> leaveBattle() async {
    leaveCount++;
    if (!_noMoreShots.isCompleted) {
      _noMoreShots.completeError(const SeaBattleOpponentException(.left));
    }
  }
}

/// The player's two-cell ship at the top-left.
const _playerShip = ShipEntity(
  id: 0,
  length: 2,
  origin: BoardCoordinate(0, 0),
);
final FleetEntity _playerFleet = const FleetEntity().withShip(_playerShip);

/// A full random fleet for the opponent, so sinking all of it wins.
final FleetEntity _opponentFleet = FleetEntity.random(Random(4));

/// A full player fleet, and the opponent shots that sink all of it.
final FleetEntity _sinkableFleet = FleetEntity.random(Random(9));
final List<BoardCoordinate> _sinkingShots = [
  for (final ship in _sinkableFleet.ships) ...ship.cells,
];

/// A cell with no ship on [fleet].
BoardCoordinate _water(FleetEntity fleet, {int skip = 0}) => [
  for (var row = 0; row < BoardCoordinate.boardSize; row++)
    for (var column = 0; column < BoardCoordinate.boardSize; column++)
      BoardCoordinate(row, column),
].where((cell) => fleet.shipAt(cell) == null).elementAt(skip);

void main() {
  late _MockStartSeaBattleUseCase startSeaBattle;
  late _MockGetRandomShotUseCase getRandomShot;

  setUpAll(() {
    if (!sl.isRegistered<AppLogger>()) {
      sl.registerSingleton<AppLogger>(const ConsoleLogger());
    }
    registerFallbackValue(const FleetEntity());
    registerFallbackValue(const SeaBattleBoardEntity());
  });

  setUp(() {
    startSeaBattle = _MockStartSeaBattleUseCase();
    getRandomShot = _MockGetRandomShotUseCase();
  });

  SeaBattleGameBloc buildBloc(
    _FakeOpponent opponent, {
    SeaBattleSide firstShooter = .player,
    FleetEntity? playerFleet,
    Duration? turnTimeLimit,
  }) {
    when(
      () => startSeaBattle(any(), firstTurn: any(named: 'firstTurn')),
    ).thenReturn(
      SeaBattleEntity(
        playerBoard: SeaBattleBoardEntity(fleet: playerFleet ?? _playerFleet),
        opponentBoard: const SeaBattleBoardEntity(),
        turn: firstShooter,
      ),
    );
    final bloc = SeaBattleGameBloc(
      playerFleet: _playerFleet,
      startSeaBattleUseCase: startSeaBattle,
      fireAtOpponentUseCase: FireAtOpponentUseCase(opponent),
      getOpponentShotUseCase: GetOpponentShotUseCase(opponent),
      reportOpponentShotUseCase: ReportOpponentShotUseCase(opponent),
      getOpponentFleetUseCase: GetOpponentFleetUseCase(opponent),
      getRandomShotUseCase: getRandomShot,
      watchOpponentLeftUseCase: WatchOpponentLeftUseCase(opponent),
      leaveSeaBattleUseCase: LeaveSeaBattleUseCase(opponent),
      turnTimeLimit: turnTimeLimit,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  test('a player miss hands the turn over, and the opponent fires back '
      'and is told the result', () async {
    final opponent = _FakeOpponent(
      fleet: _opponentFleet,
      shots: [const BoardCoordinate(5, 5)],
    );
    final missCell = _water(_opponentFleet);
    final bloc = buildBloc(opponent)..add(FireShot(missCell));
    await pumpEventQueue();

    final battle = bloc.state.battle;
    expect(battle.opponentBoard.missCells, {missCell});
    expect(battle.playerBoard.missCells, {const BoardCoordinate(5, 5)});
    expect(battle.turn, SeaBattleSide.player);
    const expected = ShotEntity(
      shooter: .opponent,
      cell: BoardCoordinate(5, 5),
      result: .miss,
    );
    expect(battle.lastShot, expected);
    expect(opponent.reported, [expected]);
  });

  test('the opponent never sees where the player ships are', () async {
    final opponent = _FakeOpponent(
      fleet: _opponentFleet,
      shots: [const BoardCoordinate(5, 5)],
    );
    buildBloc(opponent, firstShooter: .opponent);
    await pumpEventQueue();

    expect(opponent.seenBoards.single.fleet, isNull);
  });

  test('a player hit keeps the turn', () async {
    final opponent = _FakeOpponent(fleet: _opponentFleet);
    final bloc = buildBloc(opponent)
      ..add(FireShot(_opponentFleet.ships.first.origin));
    await pumpEventQueue();

    expect(bloc.state.battle.turn, SeaBattleSide.player);
    expect(bloc.state.battle.lastShot?.result, ShotResult.hit);
    expect(opponent.seenBoards, isEmpty);
  });

  test('the opponent keeps firing while it hits', () async {
    final opponent = _FakeOpponent(
      fleet: _opponentFleet,
      shots: [_playerShip.cells.first, const BoardCoordinate(5, 5)],
    );
    final bloc = buildBloc(opponent)..add(FireShot(_water(_opponentFleet)));
    await pumpEventQueue();

    expect(bloc.state.battle.playerBoard.hitCells, {
      _playerShip.cells.first,
    });
    expect(bloc.state.battle.turn, SeaBattleSide.player);
    expect(opponent.reported, hasLength(2));
  });

  test('the opponent fires first when the battle starts on its turn', () async {
    final opponent = _FakeOpponent(
      fleet: _opponentFleet,
      shots: [const BoardCoordinate(5, 5)],
    );
    final bloc = buildBloc(opponent, firstShooter: .opponent);
    await pumpEventQueue();

    expect(bloc.state.battle.playerBoard.missCells, {
      const BoardCoordinate(5, 5),
    });
    expect(bloc.state.battle.turn, SeaBattleSide.player);
  });

  test(
    'player shots at marked cells or on the opponent turn are ignored',
    () async {
      final missCell = _water(_opponentFleet);
      final opponent = _FakeOpponent(
        fleet: _opponentFleet,
        shots: [const BoardCoordinate(5, 5)],
      );
      final bloc = buildBloc(opponent)..add(FireShot(missCell));
      await pumpEventQueue();
      bloc.add(FireShot(missCell));
      await pumpEventQueue();

      expect(bloc.state.battle.opponentBoard.marked, {missCell});
    },
  );

  test(
    'losing the whole fleet ends the battle and reveals the opponent',
    () async {
      final playerFleet = FleetEntity.random(Random(9));
      final opponent = _FakeOpponent(
        fleet: _opponentFleet,
        shots: [for (final ship in playerFleet.ships) ...ship.cells],
      );
      final bloc = buildBloc(
        opponent,
        firstShooter: .opponent,
        playerFleet: playerFleet,
      );
      await pumpEventQueue(times: 200);

      expect(bloc.state.battle.winner, SeaBattleSide.opponent);
      expect(bloc.state.battle.opponentBoard.fleet, _opponentFleet);
      expect(opponent.reported, hasLength(20));
      // Online, the last answer is what tells the opponent they won, so
      // it goes out before the fleets are revealed.
      expect(opponent.reportedBeforeReveal, 20);
    },
  );

  group('settling', () {
    /// A battle the opponent wins by sinking the whole player fleet.
    Future<SeaBattleGameBloc> lose(_FakeOpponent Function() opponent) async {
      final bloc = buildBloc(
        opponent(),
        firstShooter: .opponent,
        playerFleet: _sinkableFleet,
      );
      await pumpEventQueue(times: 200);
      return bloc;
    }

    test('a battle is not settled while it is played', () async {
      final bloc = buildBloc(_FakeOpponent(fleet: _opponentFleet));
      await pumpEventQueue();

      expect(bloc.state.isSettled, isFalse);
    });

    test('a battle settles once the opponent fleet is revealed', () async {
      final bloc = await lose(
        () => _FakeOpponent(fleet: _opponentFleet, shots: _sinkingShots),
      );

      expect(bloc.state.battle.opponentBoard.fleet, _opponentFleet);
      expect(bloc.state.isSettled, isTrue);
    });

    test('a battle settles even when the reveal fails', () async {
      final bloc = await lose(
        () =>
            _FakeOpponent(fleet: _opponentFleet, shots: _sinkingShots)
              ..revealFailure = const SeaBattleOpponentException(.connection),
      );

      expect(bloc.state.battle.isOver, isTrue);
      expect(bloc.state.battle.opponentBoard.fleet, isNull);
      expect(bloc.state.isSettled, isTrue);
      expect(bloc.state.interruption, isNull);
    });
  });

  group('timed turns', () {
    test('turns are not timed without a limit', () async {
      final bloc = buildBloc(_FakeOpponent(fleet: _opponentFleet));
      await pumpEventQueue();

      expect(bloc.state.turnSecondsLeft, isNull);
    });

    test('each turn counts down from the limit', () async {
      final bloc = buildBloc(
        _FakeOpponent(fleet: _opponentFleet),
        turnTimeLimit: const Duration(seconds: 3),
      );
      await pumpEventQueue();
      expect(bloc.state.turnSecondsLeft, 3);

      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(bloc.state.turnSecondsLeft, 2);
    });

    test('a player out of time fires a random shot', () async {
      final missCell = _water(_opponentFleet);
      when(() => getRandomShot(any())).thenReturn(missCell);
      final bloc = buildBloc(
        _FakeOpponent(
          fleet: _opponentFleet,
          shots: [const BoardCoordinate(5, 5)],
        ),
        turnTimeLimit: const Duration(seconds: 1),
      );

      await Future<void>.delayed(const Duration(milliseconds: 1300));

      expect(bloc.state.battle.opponentBoard.missCells, {missCell});
    });

    test('a shot starts the countdown over', () async {
      final bloc = buildBloc(
        _FakeOpponent(fleet: _opponentFleet),
        turnTimeLimit: const Duration(seconds: 3),
      );
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(bloc.state.turnSecondsLeft, 2);

      bloc.add(FireShot(_opponentFleet.ships.first.origin));
      await pumpEventQueue();

      expect(bloc.state.turnSecondsLeft, 3);
    });
  });

  group('interruptions', () {
    test('the opponent leaving stops the battle', () async {
      final opponent = _FakeOpponent(fleet: _opponentFleet);
      final bloc = buildBloc(opponent);
      await pumpEventQueue();

      opponent.left.add(null);
      await pumpEventQueue();
      expect(bloc.state.interruption, SeaBattleOpponentFailure.left);

      bloc.add(FireShot(_water(_opponentFleet)));
      await pumpEventQueue();
      expect(bloc.state.battle.opponentBoard.marked, isEmpty);
    });

    test('a lost connection stops the battle and its timer', () async {
      final opponent = _FakeOpponent(fleet: _opponentFleet)
        ..failure = const SeaBattleOpponentException(.connection);
      final bloc = buildBloc(
        opponent,
        turnTimeLimit: const Duration(seconds: 3),
      )..add(FireShot(_water(_opponentFleet)));
      await pumpEventQueue();

      expect(bloc.state.interruption, SeaBattleOpponentFailure.connection);
      expect(bloc.state.turnSecondsLeft, isNull);
    });

    test('an opponent shot at a marked cell stops the battle', () async {
      final hit = _playerShip.cells.first;
      final opponent = _FakeOpponent(fleet: _opponentFleet, shots: [hit, hit]);
      final bloc = buildBloc(opponent, firstShooter: .opponent);
      await pumpEventQueue();

      expect(bloc.state.battle.playerBoard.hitCells, {hit});
      expect(bloc.state.interruption, SeaBattleOpponentFailure.connection);
    });

    test('the opponent running out of time is left to the opponent '
        'to decide', () async {
      final bloc = buildBloc(
        _FakeOpponent(fleet: _opponentFleet),
        firstShooter: .opponent,
        turnTimeLimit: const Duration(seconds: 1),
      );

      await Future<void>.delayed(const Duration(milliseconds: 1300));

      expect(bloc.state.interruption, isNull);
      expect(bloc.state.battle.playerBoard.marked, isEmpty);
      verifyNever(() => getRandomShot(any()));
    });

    test(
      'the player found away stops the battle as a lost connection',
      () async {
        final opponent = _FakeOpponent(fleet: _opponentFleet);
        final bloc = buildBloc(opponent);
        await pumpEventQueue();

        opponent.left.addError(const SeaBattleOpponentException(.connection));
        await pumpEventQueue();

        expect(bloc.state.interruption, SeaBattleOpponentFailure.connection);
      },
    );

    test('leaving after the battle is over is no interruption', () async {
      final playerFleet = FleetEntity.random(Random(9));
      final opponent = _FakeOpponent(
        fleet: _opponentFleet,
        shots: [for (final ship in playerFleet.ships) ...ship.cells],
      );
      final bloc = buildBloc(
        opponent,
        firstShooter: .opponent,
        playerFleet: playerFleet,
      );
      await pumpEventQueue(times: 200);

      opponent.left.add(null);
      await pumpEventQueue();

      expect(bloc.state.battle.isOver, isTrue);
      expect(bloc.state.interruption, isNull);
    });

    test('closing the battle leaves it', () async {
      final opponent = _FakeOpponent(fleet: _opponentFleet);
      final bloc = buildBloc(opponent);
      await pumpEventQueue();

      await bloc.close();

      expect(opponent.leaveCount, 1);
    });
  });
}
