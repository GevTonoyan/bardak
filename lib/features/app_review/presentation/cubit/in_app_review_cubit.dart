import 'package:bardak/features/analytics/domain/entities/events/app_events.dart';
import 'package:bardak/features/analytics/domain/usecases/log_analytics_event_usecase.dart';
import 'package:bardak/features/app_review/domain/entities/review_game.dart';
import 'package:bardak/features/app_review/domain/usecases/request_review_if_eligible_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Thin entry point that triggers the in-app review flow after a game
/// finishes. Holds no state — it just delegates to
/// [RequestReviewIfEligibleUseCase], and logs when the prompt was
/// requested.
class InAppReviewCubit extends Cubit<void> {
  InAppReviewCubit({
    required this._requestReviewIfEligibleUseCase,
    required this._logAnalyticsEventUseCase,
  }) : super(null);

  final RequestReviewIfEligibleUseCase _requestReviewIfEligibleUseCase;
  final LogAnalyticsEventUseCase _logAnalyticsEventUseCase;

  Future<void> requestReviewAfterGame(ReviewGame game) async {
    final requested = await _requestReviewIfEligibleUseCase(game);
    if (!requested) return;

    await _logAnalyticsEventUseCase(
      ReviewPromptRequestedEvent(
        game: switch (game) {
          .alias => .alias,
          .spy => .spy,
          .sudoku => .sudoku,
        },
      ),
    );
  }
}
