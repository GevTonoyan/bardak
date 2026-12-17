import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';

/// Records that a game came to its end, and when it was seen through,
/// the player's first finished game and the one that makes them engaged.
///
/// Never fails.
class LogGameEndUseCase {
  const LogGameEndUseCase(this._analyticsRepository);

  final AnalyticsRepository _analyticsRepository;

  Future<void> call(GameEndEvent event) async {
    await _analyticsRepository.logEvent(event);
    if (!event.outcome.isPlayedThrough) return;

    final game = event.game;
    final gamesFinished = await _analyticsRepository.recordGameFinished();
    if (gamesFinished == 1) {
      await _analyticsRepository.logEvent(FirstGameFinishedEvent(game: game));
    } else if (gamesFinished == EngagedPlayerEvent.gamesFinished) {
      await _analyticsRepository.logEvent(EngagedPlayerEvent(game: game));
    }
  }
}
