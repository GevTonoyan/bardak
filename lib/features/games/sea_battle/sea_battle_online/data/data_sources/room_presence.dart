import 'dart:async';

import 'package:bardak/core/di/di.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

/// Where each player's presence is kept in a room: true while connected,
/// set to false by the server itself once their connection drops.
const _presenceKey = 'presence';

/// While listened to, keeps [playerId] marked present in [room], and
/// emits once the other player has been disconnected for longer than
/// [grace] — longer than a short network drop.
Stream<void> watchOpponentAway(
  FirebaseDatabase database,
  DatabaseReference room, {
  required String playerId,
  required Duration grace,
}) {
  final presence = room.child('$_presenceKey/$playerId');

  return Stream.multi((controller) {
    Timer? absence;

    final subscriptions = [
      // Marked present on every (re)connection; the server marks this
      // player absent itself when the connection drops.
      database.ref('.info/connected').onValue.listen((event) async {
        if (event.snapshot.value != true) return;
        try {
          await presence.onDisconnect().set(false);
          await presence.set(true);
        } on FirebaseException catch (error, stackTrace) {
          // Refused once the room is deleted, as on coming back to a room
          // that was closed meanwhile; the room's watchers tell that.
          logger.warning(
            'Could not mark the player present in ${room.path}',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }, onError: controller.addError),
      room.child(_presenceKey).onValue.listen(
        (event) {
          final data = event.snapshot.value;
          final isAway =
              data is Map &&
              data.entries.any(
                (entry) => entry.key != playerId && entry.value == false,
              );
          if (!isAway) {
            absence?.cancel();
            absence = null;
          } else {
            absence ??= Timer(grace, () => controller.add(null));
          }
        },
        // Refused once the room is deleted; the room's watchers tell that.
        onError: (Object _) {},
      ),
    ];

    // The server's own absent mark stays set: the next screen of the same
    // room starts watching before this one stops, and cancelling it here
    // would cancel theirs. Once the room is deleted, the rules refuse it.
    controller.onCancel = () async {
      absence?.cancel();
      await Future.wait([
        for (final subscription in subscriptions) subscription.cancel(),
      ]);
    };
  });
}
