import 'dart:async';

import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/board_coordinate.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/fleet_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_board_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/ship_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/data/data_sources/player_absence_tracker.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/domain/entities/sea_battle_room_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/widgets.dart';

/// The battle in a room, under `sea_battle_rooms/{code}`: shots by both
/// players numbered in order, their answers, and the fleets revealed at
/// the end.
///
/// A fleet never leaves its owner's phone during the battle: the defender
/// answers each shot from its own fleet.
abstract interface class SeaBattleRemoteOpponentDataSource {
  /// Writes this player's shot number [index], at [cell].
  Future<void> fireShot(String code, int index, BoardCoordinate cell);

  /// Waits for the opponent's answer to shot number [index]: what it did,
  /// and the ship it sank.
  Future<(ShotResult, ShipEntity?)> getShotAnswer(String code, int index);

  /// Waits for the opponent's shot number [index], failing with a
  /// [TimeoutException] when it does not come within their turn.
  Future<BoardCoordinate> getOpponentShot(String code, int index);

  /// Answers the opponent's shot number [index]. A miss hands this player
  /// the turn; losing the last ship ends the battle.
  Future<void> answerShot(
    String code,
    int index, {
    required ShotResult result,
    required ShipEntity? sunkShip,
    required bool isFleetSunk,
  });

  /// Shows this player's [fleet] to the opponent, once the battle is over.
  Future<void> revealFleet(String code, FleetEntity fleet);

  /// Waits for the opponent's fleet, revealed once the battle is over.
  Future<FleetEntity> getOpponentFleet(String code);

  /// While listened to, keeps this player marked present in the room, and
  /// emits once the opponent is gone: the room was deleted, or they have
  /// been disconnected for longer than a short network drop.
  Stream<void> watchOpponentLeft(String code);

  /// Deletes the room, which ends the battle for the opponent too.
  Future<void> leaveBattle(String code);

  /// Whether this player has been online, with the app open, for long
  /// enough that the opponent's phone cannot have given up on them. When
  /// not, an opponent who seems gone is more likely this player's own
  /// absence than the opponent leaving.
  bool get hasPlayerBeenPresent;
}

/// Every wait gives up after a while, writes included: offline, Firebase
/// holds a write back without ever failing it.
class SeaBattleRemoteOpponentDataSourceImpl
    implements SeaBattleRemoteOpponentDataSource {
  SeaBattleRemoteOpponentDataSourceImpl({
    required this._database,
    required this._auth,
    PlayerAbsenceTracker? absenceTracker,
  }) : _absenceTracker = absenceTracker ?? PlayerAbsenceTracker() {
    _watchAbsence();
  }

  final FirebaseDatabase _database;
  final FirebaseAuth _auth;
  final PlayerAbsenceTracker _absenceTracker;

  @override
  bool get hasPlayerBeenPresent =>
      _absenceTracker.hasBeenPresentFor(_waitTimeout);

  static const _roomsPath = 'sea_battle_rooms';
  static const _shotsKey = 'shots';
  static const _fleetsKey = 'fleets';
  static const _turnKey = 'turn';
  static const _missAtKey = 'missAt';
  static const _statusKey = 'status';
  static const _finishedStatus = 'finished';
  static const _presenceKey = 'presence';

  /// How long the opponent may be disconnected, as on a train going
  /// through a tunnel, before they count as gone.
  static const _absenceGrace = Duration(seconds: 20);

  /// How long to wait for the server, or for the opponent to answer a
  /// shot, before giving up. Also how long after an absence this player
  /// may still find the opponent's phone gave up on them meanwhile.
  static const _waitTimeout = Duration(seconds: 30);

  /// How long to wait for the opponent's shot: their whole turn, then the
  /// random shot their phone fires when it runs out, with time for the
  /// network.
  static final Duration _opponentShotTimeout =
      SeaBattleRoomEntity.turnTimeLimit + const Duration(seconds: 10);

  static const _byKey = 'by';
  static const _rowKey = 'row';
  static const _columnKey = 'column';
  static const _resultKey = 'result';
  static const _sunkShipKey = 'sunkShip';
  static const _idKey = 'id';
  static const _lengthKey = 'length';
  static const _orientationKey = 'orientation';

  /// The player is already signed in: they created or joined the room.
  String get _playerId => _auth.currentUser!.uid;

  DatabaseReference _room(String code) => _database.ref('$_roomsPath/$code');

  /// Shot keys sort in firing order and are never read as a list, which
  /// plain numbers would be.
  static String _shotKey(int index) => 's${index.toString().padLeft(3, '0')}';

  DatabaseReference _shot(String code, int index) =>
      _room(code).child('$_shotsKey/${_shotKey(index)}');

  /// Follows this player's connection and whether the app is in the
  /// background, for the whole life of the app.
  void _watchAbsence() {
    // Starts out offline until the first connection, which is no absence.
    var hasConnected = false;
    _database.ref('.info/connected').onValue.listen((event) {
      if (event.snapshot.value == true) {
        hasConnected = true;
        _absenceTracker.markBack(.offline);
      } else if (hasConnected) {
        _absenceTracker.markAway(.offline);
      }
    });
    AppLifecycleListener(
      onHide: () => _absenceTracker.markAway(.background),
      onShow: () => _absenceTracker.markBack(.background),
    );
  }

  @override
  Future<void> fireShot(String code, int index, BoardCoordinate cell) =>
      _shot(code, index)
          .set({
            _byKey: _playerId,
            _rowKey: cell.row,
            _columnKey: cell.column,
          })
          .timeout(_waitTimeout);

  @override
  Future<(ShotResult, ShipEntity?)> getShotAnswer(String code, int index) =>
      _firstWhere(_shot(code, index), _waitTimeout, (data) {
        final result = _parseResult(data[_resultKey]);
        if (result == null) return null;
        return (result, _parseShip(data[_sunkShipKey]));
      });

  @override
  Future<BoardCoordinate> getOpponentShot(String code, int index) =>
      _firstWhere(_shot(code, index), _opponentShotTimeout, (data) {
        final (row, column) = (data[_rowKey], data[_columnKey]);
        if (data[_byKey] == _playerId || row is! int || column is! int) {
          return null;
        }
        return BoardCoordinate(row, column);
      });

  @override
  Future<void> answerShot(
    String code,
    int index, {
    required ShotResult result,
    required ShipEntity? sunkShip,
    required bool isFleetSunk,
  }) {
    final key = _shotKey(index);
    final shot = '$_shotsKey/$key';
    // One update, so the opponent never sees the answer without the turn
    // or the end of the battle that comes with it. The rules only let the
    // turn pass with the miss that passes it, named in missAt.
    return _room(code)
        .update({
          '$shot/$_resultKey': result.name,
          if (sunkShip != null) '$shot/$_sunkShipKey': _shipToJson(sunkShip),
          if (result == .miss) ...{_turnKey: _playerId, _missAtKey: key},
          if (isFleetSunk) _statusKey: _finishedStatus,
        })
        .timeout(_waitTimeout);
  }

  @override
  Future<void> revealFleet(String code, FleetEntity fleet) =>
      _room(code)
          .child('$_fleetsKey/$_playerId')
          .set([for (final ship in fleet.ships) _shipToJson(ship)])
          .timeout(_waitTimeout);

  @override
  Future<FleetEntity> getOpponentFleet(String code) =>
      _firstWhere(_room(code).child(_fleetsKey), _waitTimeout, (data) {
        for (final MapEntry(:key, :value) in data.entries) {
          if (key == _playerId || value is! List) continue;
          final ships = [for (final ship in value) _parseShip(ship)];
          if (ships.contains(null)) return null;
          return FleetEntity(ships: ships.nonNulls.toList());
        }
        return null;
      });

  @override
  Stream<void> watchOpponentLeft(String code) {
    final presence = _room(code).child('$_presenceKey/$_playerId');
    final subscriptions = <StreamSubscription<DatabaseEvent>>[];
    Timer? absence;
    late final StreamController<void> controller;

    void left() {
      if (!controller.isClosed) controller.add(null);
    }

    controller = StreamController<void>(
      onListen: () => subscriptions.addAll([
        // Marked present on every (re)connection; the server marks this
        // player absent itself when the connection drops.
        _database.ref('.info/connected').onValue.listen((event) async {
          if (event.snapshot.value != true) return;
          try {
            await presence.onDisconnect().set(false);
            await presence.set(true);
          } on FirebaseException catch (error, stackTrace) {
            // Refused once the room is deleted, as on coming back to a
            // battle that ended meanwhile; the status below tells that.
            logger.warning(
              'Could not mark the player present in room $code',
              error: error,
              stackTrace: stackTrace,
            );
          }
        }, onError: controller.addError),
        // Readable even once the room is gone, unlike the room itself.
        _room(code).child(_statusKey).onValue.listen((event) {
          if (event.snapshot.value == null) left();
        }, onError: controller.addError),
        _room(code).child(_presenceKey).onValue.listen(
          (event) {
            final data = event.snapshot.value;
            final isAway =
                data is Map &&
                data.entries.any(
                  (entry) => entry.key != _playerId && entry.value == false,
                );
            if (!isAway) {
              absence?.cancel();
              absence = null;
            } else {
              absence ??= Timer(_absenceGrace, left);
            }
          },
          // Refused once the room is deleted; the status above tells that.
          onError: (Object _) {},
        ),
      ]),
      onCancel: () async {
        absence?.cancel();
        await Future.wait([
          for (final subscription in subscriptions) subscription.cancel(),
        ]);
        await presence.onDisconnect().cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> leaveBattle(String code) => _room(code).remove();

  /// The first non-null value [parse] makes of the data at [ref], waiting
  /// up to [timeout] for it to be written if it is not there yet.
  static Future<T> _firstWhere<T>(
    DatabaseReference ref,
    Duration timeout,
    T? Function(Map<Object?, Object?> data) parse,
  ) async {
    final values = ref.onValue.map((event) {
      final data = event.snapshot.value;
      return data is Map<Object?, Object?> ? parse(data) : null;
    });
    return (await values
        .firstWhere((value) => value != null)
        .timeout(timeout))!;
  }

  static ShotResult? _parseResult(Object? value) {
    for (final result in ShotResult.values) {
      if (result.name == value) return result;
    }
    return null;
  }

  static Map<String, Object> _shipToJson(ShipEntity ship) => {
    _idKey: ship.id,
    _lengthKey: ship.length,
    _rowKey: ship.origin.row,
    _columnKey: ship.origin.column,
    _orientationKey: ship.orientation.name,
  };

  static ShipEntity? _parseShip(Object? value) {
    if (value is! Map) return null;
    final (id, length, row, column) = (
      value[_idKey],
      value[_lengthKey],
      value[_rowKey],
      value[_columnKey],
    );
    final orientation = ShipOrientation.values
        .where((o) => o.name == value[_orientationKey])
        .firstOrNull;
    if (id is! int ||
        length is! int ||
        row is! int ||
        column is! int ||
        orientation == null) {
      return null;
    }
    return ShipEntity(
      id: id,
      length: length,
      origin: BoardCoordinate(row, column),
      orientation: orientation,
    );
  }
}
