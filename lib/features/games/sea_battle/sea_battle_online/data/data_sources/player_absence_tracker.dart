/// Why this player may be away from a battle.
enum PlayerAbsence {
  /// No connection to the game server.
  offline,

  /// The app is in the background, where it may be suspended.
  background,
}

/// Keeps track of whether this player is away from the battle — offline,
/// or with the app in the background — and when they last were.
///
/// The time is taken as each absence starts and ends, so an app that was
/// suspended meanwhile still learns how long it was gone.
class PlayerAbsenceTracker {
  PlayerAbsenceTracker({this._now = DateTime.now});

  final DateTime Function() _now;

  final _absences = <PlayerAbsence>{};

  /// The last moment this player was away; null if they never were.
  DateTime? _lastAwayAt;

  void markAway(PlayerAbsence absence) {
    _absences.add(absence);
    _lastAwayAt = _now();
  }

  void markBack(PlayerAbsence absence) {
    if (_absences.remove(absence)) _lastAwayAt = _now();
  }

  /// Whether this player is here now, and has been for at least [period].
  bool hasBeenPresentFor(Duration period) {
    final lastAwayAt = _lastAwayAt;
    return _absences.isEmpty &&
        (lastAwayAt == null || _now().difference(lastAwayAt) >= period);
  }
}
