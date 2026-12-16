import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:bardak/features/analytics/domain/entities/game_outcome.dart';
import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:bardak/features/analytics/domain/usecases/log_game_end_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnalyticsRepository extends Mock implements AnalyticsRepository {}

void main() {
  late _MockAnalyticsRepository repository;

  setUpAll(() {
    registerFallbackValue(const FirstGameFinishedEvent(game: .alias));
  });

  setUp(() {
    repository = _MockAnalyticsRepository();
    when(() => repository.logEvent(any())).thenAnswer((_) async {});
  });

  /// The events sent, in order.
  List<AnalyticsEvent> logged() => [
    for (final call in verify(
      () => repository.logEvent(captureAny()),
    ).captured)
      call as AnalyticsEvent,
  ];

  GameEndEvent endedBy(GameOutcome outcome) =>
      GameEndEvent(game: .seaBattle, mode: 'online', outcome: outcome);

  Future<void> end(GameOutcome outcome, {required int gamesFinished}) {
    when(
      () => repository.recordGameFinished(),
    ).thenAnswer((_) async => gamesFinished);
    return LogGameEndUseCase(repository)(endedBy(outcome));
  }

  test('is sent', () async {
    await end(.won, gamesFinished: 2);

    expect(logged(), [endedBy(.won)]);
  });

  test("of the player's first game makes them a new player", () async {
    await end(.won, gamesFinished: 1);

    expect(logged(), [
      endedBy(.won),
      const FirstGameFinishedEvent(game: .seaBattle),
    ]);
  });

  test('of their third game makes them engaged', () async {
    await end(.lost, gamesFinished: 3);

    expect(logged(), [
      endedBy(.lost),
      const EngagedPlayerEvent(game: .seaBattle),
    ]);
  });

  test('by a lost connection is not counted as finished', () async {
    await end(.connectionLost, gamesFinished: 1);

    verifyNever(() => repository.recordGameFinished());
    expect(logged(), [endedBy(.connectionLost)]);
  });
}
