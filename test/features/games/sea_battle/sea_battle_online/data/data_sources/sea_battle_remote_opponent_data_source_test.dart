import 'dart:async';

import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/logging/app_logger.dart';
import 'package:bardak/core/logging/console_logger.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/board_coordinate.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/fleet_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_board_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/ship_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/data/data_sources/player_absence_tracker.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/data/data_sources/sea_battle_remote_opponent_data_source.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fake_realtime_database.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

void main() {
  const code = 'ABC234';
  const room = 'sea_battle_rooms/$code';
  const player = 'host';
  const opponent = 'guest';
  const cell = BoardCoordinate(3, 4);
  const ship = ShipEntity(
    id: 2,
    length: 3,
    origin: BoardCoordinate(1, 2),
    orientation: .vertical,
  );
  const shipJson = {
    'id': 2,
    'length': 3,
    'row': 1,
    'column': 2,
    'orientation': 'vertical',
  };

  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final start = DateTime(2026);

  late FakeRealtimeDatabase database;
  late _MockAuth auth;

  setUpAll(() {
    if (!sl.isRegistered<AppLogger>()) {
      sl.registerSingleton<AppLogger>(const ConsoleLogger());
    }
  });

  setUp(() {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    database = FakeRealtimeDatabase()
      ..serverSet(room, {
        'host': player,
        'guest': opponent,
        'status': 'battle',
        'turn': player,
      });
    final user = _MockUser();
    when(() => user.uid).thenReturn(player);
    auth = _MockAuth();
    when(() => auth.currentUser).thenReturn(user);
  });

  /// Moves the app through [states] one by one, as the platform does.
  void moveApp(List<AppLifecycleState> states) {
    states.forEach(binding.handleAppLifecycleStateChanged);
  }

  /// The data source, made in [async] so its clock and timers are fake.
  SeaBattleRemoteOpponentDataSourceImpl dataSource(FakeAsync async) {
    final dataSource = SeaBattleRemoteOpponentDataSourceImpl(
      database: database,
      auth: auth,
      absenceTracker: PlayerAbsenceTracker(
        now: () => start.add(async.elapsed),
      ),
    );
    async.flushMicrotasks();
    return dataSource;
  }

  group('shots', () {
    test('a shot is written under its number, by the player', () {
      fakeAsync((async) {
        unawaited(dataSource(async).fireShot(code, 12, cell));
        async.flushMicrotasks();

        expect(database.valueAt('$room/shots/s012'), {
          'by': player,
          'row': 3,
          'column': 4,
        });
      });
    });

    test('a shot that cannot be sent gives up after a while', () {
      fakeAsync((async) {
        database.holdWrites = true;
        Object? error;
        unawaited(
          dataSource(async).fireShot(code, 0, cell).catchError((Object e) {
            error = e;
          }),
        );

        async.elapse(const Duration(seconds: 29));
        expect(error, isNull);

        async.elapse(const Duration(seconds: 2));
        expect(error, isA<TimeoutException>());
      });
    });

    test("the answer to the player's shot is waited for", () {
      fakeAsync((async) {
        (ShotResult, ShipEntity?)? answer;
        unawaited(
          dataSource(
            async,
          ).getShotAnswer(code, 0).then((value) => answer = value),
        );
        database.serverSet('$room/shots/s000', {
          'by': player,
          'row': 1,
          'column': 2,
        });
        async.flushMicrotasks();
        expect(answer, isNull);

        // Written together, as the opponent answers.
        database.serverSet('$room/shots/s000', {
          'by': player,
          'row': 1,
          'column': 2,
          'result': 'sunk',
          'sunkShip': shipJson,
        });
        async.flushMicrotasks();

        expect(answer, (ShotResult.sunk, ship));
      });
    });

    test("an answer that never comes means the opponent's phone gave up", () {
      fakeAsync((async) {
        Object? error;
        unawaited(
          dataSource(async).getShotAnswer(code, 0).catchError((Object e) {
            error = e;
            return (ShotResult.miss, null);
          }),
        );

        async.elapse(const Duration(seconds: 31));

        expect(error, isA<TimeoutException>());
      });
    });

    test("the opponent's shot is waited for, not the player's own", () {
      fakeAsync((async) {
        BoardCoordinate? shot;
        unawaited(
          dataSource(
            async,
          ).getOpponentShot(code, 4).then((value) => shot = value),
        );
        database.serverSet('$room/shots/s004', {
          'by': player,
          'row': 0,
          'column': 0,
        });
        async.flushMicrotasks();
        expect(shot, isNull);

        database.serverSet('$room/shots/s004', {
          'by': opponent,
          'row': 5,
          'column': 6,
        });
        async.flushMicrotasks();

        expect(shot, const BoardCoordinate(5, 6));
      });
    });

    test("the opponent's shot is waited for through their whole turn, "
        'and a little longer', () {
      fakeAsync((async) {
        Object? error;
        unawaited(
          dataSource(async).getOpponentShot(code, 0).catchError((Object e) {
            error = e;
            return cell;
          }),
        );

        async.elapse(const Duration(seconds: 29));
        expect(error, isNull);

        async.elapse(const Duration(seconds: 2));
        expect(error, isA<TimeoutException>());
      });
    });
  });

  group('answers', () {
    Future<void> answer(
      SeaBattleRemoteOpponentDataSourceImpl dataSource,
      ShotResult result, {
      ShipEntity? sunkShip,
      bool isFleetSunk = false,
    }) => dataSource.answerShot(
      code,
      7,
      result: result,
      sunkShip: sunkShip,
      isFleetSunk: isFleetSunk,
    );

    test('a miss hands the player the turn, naming the shot', () {
      fakeAsync((async) {
        database.serverSet('$room/turn', opponent);
        unawaited(answer(dataSource(async), .miss));
        async.flushMicrotasks();

        expect(database.valueAt('$room/shots/s007/result'), 'miss');
        expect(database.valueAt('$room/turn'), player);
        expect(database.valueAt('$room/missAt'), 's007');
      });
    });

    test('a hit keeps the turn with the opponent', () {
      fakeAsync((async) {
        database.serverSet('$room/turn', opponent);
        unawaited(answer(dataSource(async), .hit));
        async.flushMicrotasks();

        expect(database.valueAt('$room/shots/s007/result'), 'hit');
        expect(database.valueAt('$room/turn'), opponent);
        expect(database.valueAt('$room/missAt'), isNull);
      });
    });

    test('losing the last ship names it and ends the battle', () {
      fakeAsync((async) {
        unawaited(
          answer(dataSource(async), .sunk, sunkShip: ship, isFleetSunk: true),
        );
        async.flushMicrotasks();

        expect(database.valueAt('$room/shots/s007/sunkShip'), shipJson);
        expect(database.valueAt('$room/status'), 'finished');
      });
    });

    test('an answer that cannot be sent gives up after a while', () {
      fakeAsync((async) {
        database.holdWrites = true;
        Object? error;
        unawaited(
          answer(dataSource(async), .miss).catchError((Object e) {
            error = e;
          }),
        );

        async.elapse(const Duration(seconds: 31));

        expect(error, isA<TimeoutException>());
      });
    });
  });

  group('the end of the battle', () {
    final fleet = const FleetEntity().withShip(ship);

    test("the player's fleet is revealed under their id", () {
      fakeAsync((async) {
        unawaited(dataSource(async).revealFleet(code, fleet));
        async.flushMicrotasks();

        expect(database.valueAt('$room/fleets/$player'), [shipJson]);
      });
    });

    test("the opponent's fleet is waited for, not the player's own", () {
      fakeAsync((async) {
        FleetEntity? revealed;
        unawaited(
          dataSource(
            async,
          ).getOpponentFleet(code).then((value) => revealed = value),
        );
        database.serverSet('$room/fleets/$player', [shipJson]);
        async.flushMicrotasks();
        expect(revealed, isNull);

        database.serverSet('$room/fleets/$opponent', [shipJson]);
        async.flushMicrotasks();

        expect(revealed, fleet);
      });
    });

    test('a broken fleet is not taken for the opponent fleet', () {
      fakeAsync((async) {
        FleetEntity? revealed;
        unawaited(
          dataSource(
            async,
          ).getOpponentFleet(code).then((value) => revealed = value),
        );
        database.serverSet('$room/fleets/$opponent', [
          {'id': 'two'},
        ]);
        async.flushMicrotasks();

        expect(revealed, isNull);
      });
    });

    test('the reveal keeps the player from the result only briefly', () {
      fakeAsync((async) {
        Object? error;
        unawaited(
          dataSource(async).getOpponentFleet(code).catchError((Object e) {
            error = e;
            return fleet;
          }),
        );

        async.elapse(const Duration(seconds: 11));

        expect(error, isA<TimeoutException>());
      });
    });
  });

  group('the opponent leaving', () {
    test('the room being deleted means the opponent left', () {
      fakeAsync((async) {
        var left = 0;
        dataSource(async).watchOpponentLeft(code).listen((_) => left++);
        async.flushMicrotasks();
        expect(left, 0);

        database.serverSet(room, null);
        async.flushMicrotasks();

        expect(left, 1);
      });
    });

    test('an opponent disconnected for over 20 seconds has left', () {
      fakeAsync((async) {
        var left = 0;
        dataSource(async).watchOpponentLeft(code).listen((_) => left++);
        async.flushMicrotasks();
        expect(database.valueAt('$room/presence/$player'), isTrue);

        database.serverSet('$room/presence/$opponent', false);
        async.elapse(const Duration(seconds: 19));
        expect(left, 0);

        async.elapse(const Duration(seconds: 2));
        expect(left, 1);
      });
    });

    test('leaving the battle deletes the room', () {
      fakeAsync((async) {
        unawaited(dataSource(async).leaveBattle(code));
        async.flushMicrotasks();

        expect(database.valueAt(room), isNull);
      });
    });
  });

  group('whether the player has been present', () {
    test('a player who never left has been present', () {
      fakeAsync((async) {
        expect(dataSource(async).hasPlayerBeenPresent, isTrue);
      });
    });

    test('the first connection is no absence', () {
      fakeAsync((async) {
        database.disconnect();
        final source = dataSource(async);

        database.reconnect();
        async.flushMicrotasks();

        expect(source.hasPlayerBeenPresent, isTrue);
      });
    });

    test('a player offline, or back only lately, has not', () {
      fakeAsync((async) {
        final source = dataSource(async);

        database.disconnect();
        async.flushMicrotasks();
        expect(source.hasPlayerBeenPresent, isFalse);

        async.elapse(const Duration(seconds: 10));
        database.reconnect();
        async.elapse(const Duration(seconds: 29));
        expect(source.hasPlayerBeenPresent, isFalse);

        async.elapse(const Duration(seconds: 1));
        expect(source.hasPlayerBeenPresent, isTrue);
      });
    });

    test('a player with the app in the background, or back from it only '
        'lately, has not', () {
      fakeAsync((async) {
        final source = dataSource(async);

        moveApp([.inactive, .hidden]);
        expect(source.hasPlayerBeenPresent, isFalse);

        async.elapse(const Duration(minutes: 2));
        moveApp([.inactive, .resumed]);
        expect(source.hasPlayerBeenPresent, isFalse);

        async.elapse(const Duration(seconds: 30));
        expect(source.hasPlayerBeenPresent, isTrue);
      });
    });
  });
}
