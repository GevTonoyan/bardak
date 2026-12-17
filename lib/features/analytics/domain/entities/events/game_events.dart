import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:bardak/features/analytics/domain/entities/analytics_game.dart';
import 'package:bardak/features/analytics/domain/entities/game_outcome.dart';

const _gameKey = 'game';
const _modeKey = 'mode';

/// A game began: which one, and how it was set up.
///
/// Every game sends the same event, so their funnels compare side by side.
final class GameStartEvent extends AnalyticsEvent {
  const GameStartEvent._({
    required this.game,
    this.mode,
    this.setup = const {},
  });

  /// An Alias game with the words of the pack with id [pack].
  GameStartEvent.alias({
    required String mode,
    required String pack,
    required int teams,
    required int roundDuration,
    required int pointsToWin,
  }) : this._(
         game: .alias,
         mode: mode,
         setup: {
           'pack': pack,
           'teams': teams,
           'round_duration': roundDuration,
           'points_to_win': pointsToWin,
         },
       );

  /// A Spy game with the pack with id [pack]. A pack the player made is
  /// sent as `custom`: its id means nothing outside their phone.
  GameStartEvent.spy({
    required String pack,
    required bool isCustomPack,
    required int players,
    required int spies,
    required int roundDuration,
  }) : this._(
         game: .spy,
         setup: {
           'pack': isCustomPack ? 'custom' : pack,
           'players': players,
           'spies': spies,
           'round_duration': roundDuration,
         },
       );

  /// A Sudoku of [boardSize]. The small board has no [difficulty].
  GameStartEvent.sudoku({required String boardSize, String? difficulty})
    : this._(
        game: .sudoku,
        mode: boardSize,
        setup: {'difficulty': ?difficulty},
      );

  /// A Sea Battle in [mode], solo or online. Solo has a [botDifficulty].
  GameStartEvent.seaBattle({required String mode, String? botDifficulty})
    : this._(
        game: .seaBattle,
        mode: mode,
        setup: {'bot_difficulty': ?botDifficulty},
      );

  final AnalyticsGame game;

  /// The game's mode, when it has more than one.
  final String? mode;

  /// How the game was set up, under the names analytics shows.
  final Map<String, Object> setup;

  @override
  String get name => 'game_start';

  @override
  Map<String, Object> get parameters => {
    _gameKey: game.id,
    _modeKey: ?mode,
    ...setup,
  };
}

/// A game came to its end.
final class GameEndEvent extends AnalyticsEvent {
  const GameEndEvent({required this.game, required this.outcome, this.mode});

  final AnalyticsGame game;
  final String? mode;
  final GameOutcome outcome;

  @override
  String get name => 'game_end';

  @override
  Map<String, Object> get parameters => {
    _gameKey: game.id,
    _modeKey: ?mode,
    'outcome': outcome.id,
  };
}

/// A game was left before its end: where players give up on it.
final class GameQuitEvent extends AnalyticsEvent {
  const GameQuitEvent({required this.game, this.mode, this.stage});

  final AnalyticsGame game;
  final String? mode;

  /// How far the game got, in its own terms, such as `round_2`.
  final String? stage;

  @override
  String get name => 'game_quit';

  @override
  Map<String, Object> get parameters => {
    _gameKey: game.id,
    _modeKey: ?mode,
    'stage': ?stage,
  };
}

/// The player finished a game for the first time: a new player who got
/// into the app.
final class FirstGameFinishedEvent extends AnalyticsEvent {
  const FirstGameFinishedEvent({required this.game});

  /// The game they finished.
  final AnalyticsGame game;

  @override
  String get name => 'first_game_finished';

  @override
  Map<String, Object> get parameters => {_gameKey: game.id};
}

/// The player finished their [gamesFinished]th game: one who keeps
/// playing, the player ads should find more of.
final class EngagedPlayerEvent extends AnalyticsEvent {
  const EngagedPlayerEvent({required this.game});

  /// How many games make a player engaged.
  static const gamesFinished = 3;

  /// The game that made them engaged.
  final AnalyticsGame game;

  @override
  String get name => 'engaged_player';

  @override
  Map<String, Object> get parameters => {_gameKey: game.id};
}
