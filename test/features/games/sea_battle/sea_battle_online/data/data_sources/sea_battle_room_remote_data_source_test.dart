import 'dart:math';

import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/logging/app_logger.dart';
import 'package:bardak/core/logging/console_logger.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/data/data_sources/sea_battle_room_remote_data_source.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/domain/entities/sea_battle_room_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/domain/exceptions/sea_battle_room_exception.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fake_realtime_database.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockCredential extends Mock implements UserCredential {}

void main() {
  const code = 'ABC234';
  const room = 'sea_battle_rooms/$code';
  const host = 'host';
  const guest = 'guest';

  final permissionDenied = FirebaseException(
    plugin: 'firebase_database',
    code: 'permission-denied',
  );

  late FakeRealtimeDatabase database;
  late _MockAuth auth;
  late _MockUser user;

  setUpAll(() {
    if (!sl.isRegistered<AppLogger>()) {
      sl.registerSingleton<AppLogger>(const ConsoleLogger());
    }
  });

  _MockUser signedInAs(String id) {
    final user = _MockUser();
    when(() => user.uid).thenReturn(id);
    when(user.getIdToken).thenAnswer((_) async => 'token');
    return user;
  }

  setUp(() {
    database = FakeRealtimeDatabase();
    user = signedInAs(host);
    auth = _MockAuth();
    when(() => auth.currentUser).thenReturn(user);
  });

  SeaBattleRoomRemoteDataSourceImpl dataSource({Random? random}) =>
      SeaBattleRoomRemoteDataSourceImpl(
        database: database,
        auth: auth,
        random: random,
      );

  /// A room as the host left it, waiting for a guest.
  void openRoom({
    String status = 'waiting',
    DateTime? createdAt,
    String? guest,
  }) => database.serverSet(room, {
    'host': host,
    'status': status,
    'createdAt': (createdAt ?? DateTime.now()).millisecondsSinceEpoch,
    'guest': ?guest,
  });

  Matcher failsWith(SeaBattleRoomFailure reason) => throwsA(
    isA<SeaBattleRoomException>().having(
      (error) => error.reason,
      'reason',
      reason,
    ),
  );

  group('signing in', () {
    test('a signed-in player keeps their account', () async {
      await dataSource().markReady(code);

      verifyNever(auth.signInAnonymously);
      expect(database.valueAt('$room/ready/$host'), isTrue);
    });

    test('a player whose account is gone gets a new one', () async {
      when(user.getIdToken).thenThrow(
        FirebaseAuthException(code: 'user-not-found'),
      );
      when(auth.signOut).thenAnswer((_) async {});
      final credential = _MockCredential();
      final newUser = signedInAs('new');
      when(() => credential.user).thenReturn(newUser);
      when(auth.signInAnonymously).thenAnswer((_) async => credential);

      await dataSource().markReady(code);

      verify(auth.signOut).called(1);
      expect(database.valueAt('$room/ready/new'), isTrue);
    });

    test('a player without a connection keeps their account', () async {
      when(user.getIdToken).thenThrow(
        FirebaseAuthException(code: 'network-request-failed'),
      );

      await expectLater(
        dataSource().markReady(code),
        throwsA(isA<FirebaseAuthException>()),
      );
      verifyNever(auth.signOut);
    });

    test('a player never signed in is signed in anonymously', () async {
      when(() => auth.currentUser).thenReturn(null);
      final credential = _MockCredential();
      when(() => credential.user).thenReturn(user);
      when(auth.signInAnonymously).thenAnswer((_) async => credential);

      await dataSource().markReady(code);

      verify(auth.signInAnonymously).called(1);
    });
  });

  group('creating a room', () {
    test('the host waits in a new room, stamped by the server', () async {
      final created = await dataSource().createRoom();

      expect(created.role, SeaBattleRoomRole.host);
      expect(created.status, SeaBattleRoomStatus.waiting);
      expect(created.hasOpponent, isFalse);
      final stored = database.valueAt('sea_battle_rooms/${created.code}');
      expect(stored, {
        'host': host,
        'status': 'waiting',
        'createdAt': isA<int>(),
      });
    });

    test('a taken code is followed by another', () async {
      var refusals = 1;
      database.writeError = (_) => refusals-- > 0 ? permissionDenied : null;

      final created = await dataSource(random: Random(1)).createRoom();

      expect(database.valueAt('sea_battle_rooms/${created.code}'), isNotNull);
    });

    test('creating gives up after a few taken codes', () async {
      database.writeError = (_) => permissionDenied;

      await expectLater(
        dataSource().createRoom(),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  group('joining a room', () {
    setUp(() => when(() => user.uid).thenReturn(guest));

    test('the guest takes the seat and placing starts', () async {
      openRoom();

      final joined = await dataSource().joinRoom(code);

      expect(joined.role, SeaBattleRoomRole.guest);
      expect(joined.status, SeaBattleRoomStatus.placing);
      expect(database.valueAt('$room/guest'), guest);
      expect(database.valueAt('$room/status'), 'placing');
    });

    test('a code that could never have been made is not looked up', () {
      expect(dataSource().joinRoom('../x'), failsWith(.notFound));
      expect(dataSource().joinRoom('ABC23O'), failsWith(.notFound));
    });

    test('a room that does not exist is not found', () {
      expect(dataSource().joinRoom(code), failsWith(.notFound));
    });

    test('a room over an hour old is not found', () {
      openRoom(
        createdAt: DateTime.now().subtract(const Duration(minutes: 61)),
      );

      expect(dataSource().joinRoom(code), failsWith(.notFound));
    });

    test('a room already playing is full', () {
      openRoom(status: 'placing', guest: 'someone');

      expect(dataSource().joinRoom(code), failsWith(.full));
    });

    test('a seat taken by someone else in the meantime is full', () {
      openRoom();
      database.writeError = (_) => permissionDenied;

      expect(dataSource().joinRoom(code), failsWith(.full));
    });
  });

  group('watching a room', () {
    test('the room is seen from the player side', () async {
      openRoom(status: 'battle', guest: guest);
      database
        ..serverSet('$room/ready', {host: true, guest: true})
        ..serverSet('$room/turn', guest);

      final watched = await dataSource().watchRoom(code).first;

      expect(
        watched,
        const SeaBattleRoomEntity(
          code: code,
          role: .host,
          status: .battle,
          hasOpponent: true,
          isPlayerReady: true,
          isOpponentReady: true,
          firstTurn: .opponent,
        ),
      );
    });

    test('a room that is gone, or unreadable, is null', () async {
      expect(await dataSource().watchRoom(code).first, isNull);

      database.serverSet(room, {'host': host, 'status': 'lost'});
      expect(await dataSource().watchRoom(code).first, isNull);
    });

    test('watching keeps the player marked present', () {
      fakeAsync((async) {
        openRoom(status: 'placing', guest: guest);

        dataSource().watchRoom(code).listen((_) {});
        async.flushMicrotasks();

        expect(database.valueAt('$room/presence/$host'), isTrue);
      });
    });

    test('a room the other player has abandoned is closed', () {
      fakeAsync((async) {
        openRoom(status: 'placing', guest: guest);
        final rooms = <SeaBattleRoomEntity?>[];
        dataSource().watchRoom(code).listen(rooms.add);
        async.flushMicrotasks();

        database.serverSet('$room/presence/$guest', false);
        async.elapse(const Duration(seconds: 59));
        expect(rooms.last, isNotNull);

        async.elapse(const Duration(seconds: 2));
        expect(rooms.last, isNull);
        expect(database.valueAt(room), isNull);
      });
    });

    test('a player back within a minute keeps the room', () {
      fakeAsync((async) {
        openRoom(status: 'placing', guest: guest);
        dataSource().watchRoom(code).listen((_) {});
        async.flushMicrotasks();

        database.serverSet('$room/presence/$guest', false);
        async.elapse(const Duration(seconds: 50));
        database.serverSet('$room/presence/$guest', true);
        async.elapse(const Duration(minutes: 2));

        expect(database.valueAt(room), isNotNull);
      });
    });
  });

  group('playing in a room', () {
    test('leaving deletes the room', () async {
      openRoom();

      await dataSource().leaveRoom(code);
      await pumpEventQueue();

      expect(database.valueAt(room), isNull);
    });

    test('leaving never waits for the server, nor fails on it', () async {
      openRoom();
      database.writeError = (_) => permissionDenied;

      await dataSource().leaveRoom(code);
      await pumpEventQueue();

      expect(database.valueAt(room), isNotNull);
    });

    test('the host starts the battle with a first turn', () async {
      openRoom(status: 'placing', guest: guest);

      await dataSource(random: Random(3)).startBattle(code);

      expect(database.valueAt('$room/status'), 'battle');
      expect(database.valueAt('$room/turn'), isIn([host, guest]));
    });

    test('either player may fire first', () async {
      final firsts = <Object?>{};
      for (var seed = 0; seed < 20; seed++) {
        openRoom(status: 'placing', guest: guest);
        await dataSource(random: Random(seed)).startBattle(code);
        firsts.add(database.valueAt('$room/turn'));
      }

      expect(firsts, {host, guest});
    });

    test('a battle cannot start without a guest', () {
      openRoom(status: 'placing');

      expect(dataSource().startBattle(code), throwsStateError);
    });
  });
}
