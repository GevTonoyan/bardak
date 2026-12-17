/// The games analytics tells apart.
enum AnalyticsGame {
  alias,
  spy,
  sudoku,
  seaBattle;

  /// How the game is named in analytics.
  String get id => switch (this) {
    alias => 'alias',
    spy => 'spy',
    sudoku => 'sudoku',
    seaBattle => 'sea_battle',
  };
}
