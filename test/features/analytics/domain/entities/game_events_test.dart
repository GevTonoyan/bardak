import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a start names the game, its mode and setup', () {
    final event = GameStartEvent.alias(
      mode: 'single_word',
      pack: 'football',
      teams: 2,
      roundDuration: 60,
      pointsToWin: 50,
    );

    expect(event.name, 'game_start');
    expect(event.parameters, {
      'game': 'alias',
      'mode': 'single_word',
      'pack': 'football',
      'teams': 2,
      'round_duration': 60,
      'points_to_win': 50,
    });
  });

  test('a start leaves out what the game does not have', () {
    expect(GameStartEvent.sudoku(boardSize: 'small').parameters, {
      'game': 'sudoku',
      'mode': 'small',
    });
    expect(GameStartEvent.seaBattle(mode: 'online').parameters, {
      'game': 'sea_battle',
      'mode': 'online',
    });
  });

  test("a Spy start names its pack, or only that it is the player's", () {
    GameStartEvent spyStart({required bool isCustomPack}) => GameStartEvent.spy(
      pack: 'places',
      isCustomPack: isCustomPack,
      players: 6,
      spies: 2,
      roundDuration: 300,
    );

    expect(spyStart(isCustomPack: false).parameters, {
      'game': 'spy',
      'pack': 'places',
      'players': 6,
      'spies': 2,
      'round_duration': 300,
    });
    expect(spyStart(isCustomPack: true).parameters['pack'], 'custom');
  });

  test('an end names how the game ended', () {
    const event = GameEndEvent(game: .spy, outcome: .timeUp);

    expect(event.name, 'game_end');
    expect(event.parameters, {'game': 'spy', 'outcome': 'time_up'});
  });

  test('a quit says where the game got to', () {
    const event = GameQuitEvent(
      game: .alias,
      mode: 'card',
      stage: 'round_2',
    );

    expect(event.name, 'game_quit');
    expect(event.parameters, {
      'game': 'alias',
      'mode': 'card',
      'stage': 'round_2',
    });
  });

  test('the milestones name the game that reached them', () {
    expect(
      const FirstGameFinishedEvent(game: .sudoku).name,
      'first_game_finished',
    );
    expect(const EngagedPlayerEvent(game: .sudoku).parameters, {
      'game': 'sudoku',
    });
    expect(const EngagedPlayerEvent(game: .sudoku).name, 'engaged_player');
  });
}
