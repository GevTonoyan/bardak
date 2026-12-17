/// How a game came to its end.
enum GameOutcome {
  /// Played to the end, with no winner on this phone: Alias, where teams
  /// share the phone.
  completed,
  won,
  lost,

  /// Spy: the round ran out of time.
  timeUp,

  /// Spy: the players stopped the round, having found the spy.
  stopped,

  /// Online: the opponent left, which wins the battle for the player.
  opponentLeft,

  /// Online: the connection broke the battle off.
  connectionLost;

  /// How the outcome is named in analytics.
  String get id => switch (this) {
    completed => 'completed',
    won => 'won',
    lost => 'lost',
    timeUp => 'time_up',
    stopped => 'stopped',
    opponentLeft => 'opponent_left',
    connectionLost => 'connection_lost',
  };

  /// Whether the player saw the game through, which counts it among the
  /// games they finished. A broken connection does not.
  bool get isPlayedThrough => this != connectionLost;
}
