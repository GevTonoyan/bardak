import 'dart:async';

import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/logging/app_logger.dart';
import 'package:bardak/core/logging/console_logger.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/data/data_sources/room_presence.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_realtime_database.dart';

void main() {
  const room = 'sea_battle_rooms/ABC234';
  const player = 'host';
  const opponent = 'guest';
  const grace = Duration(seconds: 20);

  late FakeRealtimeDatabase database;

  setUpAll(() {
    if (!sl.isRegistered<AppLogger>()) {
      sl.registerSingleton<AppLogger>(const ConsoleLogger());
    }
  });

  setUp(() {
    database = FakeRealtimeDatabase()
      ..serverSet(room, {'host': player, 'guest': opponent});
  });

  /// Watches the room in [async], counting the times the opponent is away.
  (StreamSubscription<void>, List<void>) watch(FakeAsync async) {
    final events = <void>[];
    final watching = (
      watchOpponentAway(
        database,
        database.ref(room),
        playerId: player,
        grace: grace,
      ).listen(events.add),
      events,
    );
    async.flushMicrotasks();
    return watching;
  }

  test('marks the player present, and absent once disconnected', () {
    fakeAsync((async) {
      watch(async);

      expect(database.valueAt('$room/presence/$player'), isTrue);
      expect(database.onDisconnectWrites, {'$room/presence/$player': false});

      database.disconnect();
      expect(database.valueAt('$room/presence/$player'), isFalse);
    });
  });

  test('marks the player present again on reconnecting', () {
    fakeAsync((async) {
      watch(async);
      database.disconnect();
      async.flushMicrotasks();

      database.reconnect();
      async.flushMicrotasks();

      expect(database.valueAt('$room/presence/$player'), isTrue);
      expect(database.onDisconnectWrites, isNotEmpty);
    });
  });

  test('emits once the opponent has been away longer than the grace', () {
    fakeAsync((async) {
      final (_, events) = watch(async);

      database.serverSet('$room/presence/$opponent', false);
      async.elapse(grace - const Duration(seconds: 1));
      expect(events, isEmpty);

      async.elapse(const Duration(seconds: 2));
      expect(events, hasLength(1));
    });
  });

  test('an opponent back within the grace is not away', () {
    fakeAsync((async) {
      final (_, events) = watch(async);

      database.serverSet('$room/presence/$opponent', false);
      async.elapse(const Duration(seconds: 10));
      database.serverSet('$room/presence/$opponent', true);
      async.elapse(grace * 2);

      expect(events, isEmpty);
    });
  });

  test('an opponent yet to be marked present is not away', () {
    fakeAsync((async) {
      final (_, events) = watch(async);

      async.elapse(grace * 2);

      expect(events, isEmpty);
    });
  });

  test("the player's own absence is not the opponent's", () {
    fakeAsync((async) {
      final (_, events) = watch(async);

      database.serverSet('$room/presence/$player', false);
      async.elapse(grace * 2);

      expect(events, isEmpty);
    });
  });

  test('a refused presence mark is logged, not thrown', () {
    fakeAsync((async) {
      database.writeError = (path) => FirebaseException(
        plugin: 'firebase_database',
        code: 'permission-denied',
      );

      watch(async);

      expect(database.valueAt('$room/presence/$player'), isNull);
    });
  });

  test('stopping drops the opponent countdown', () {
    fakeAsync((async) {
      final (subscription, events) = watch(async);

      database.serverSet('$room/presence/$opponent', false);
      unawaited(subscription.cancel());
      async.elapse(grace * 2);

      expect(events, isEmpty);
    });
  });

  test("stopping keeps the server's absent mark, which the next screen of "
      'the same room relies on', () {
    fakeAsync((async) {
      final (subscription, _) = watch(async);

      unawaited(subscription.cancel());
      async.flushMicrotasks();

      expect(database.onDisconnectWrites, {'$room/presence/$player': false});
    });
  });
}
