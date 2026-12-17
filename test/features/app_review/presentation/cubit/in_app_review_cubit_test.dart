import 'package:bardak/features/analytics/domain/entities/events/app_events.dart';
import 'package:bardak/features/analytics/domain/usecases/log_analytics_event_usecase.dart';
import 'package:bardak/features/app_review/domain/entities/review_game.dart';
import 'package:bardak/features/app_review/domain/usecases/request_review_if_eligible_usecase.dart';
import 'package:bardak/features/app_review/presentation/cubit/in_app_review_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRequestReviewIfEligible extends Mock
    implements RequestReviewIfEligibleUseCase {}

class _MockLogAnalyticsEvent extends Mock implements LogAnalyticsEventUseCase {}

void main() {
  late _MockRequestReviewIfEligible requestReview;
  late _MockLogAnalyticsEvent logAnalyticsEvent;

  setUpAll(() {
    registerFallbackValue(const StoreListingOpenedEvent());
  });

  setUp(() {
    requestReview = _MockRequestReviewIfEligible();
    logAnalyticsEvent = _MockLogAnalyticsEvent();
    when(() => logAnalyticsEvent(any())).thenAnswer((_) async {});
  });

  Future<void> finish(ReviewGame game) async {
    final cubit = InAppReviewCubit(
      requestReviewIfEligibleUseCase: requestReview,
      logAnalyticsEventUseCase: logAnalyticsEvent,
    );
    addTearDown(cubit.close);
    await cubit.requestReviewAfterGame(game);
  }

  test('a requested prompt is logged with its game', () async {
    when(() => requestReview(ReviewGame.spy)).thenAnswer((_) async => true);

    await finish(ReviewGame.spy);

    verify(() => requestReview(ReviewGame.spy)).called(1);
    verify(
      () => logAnalyticsEvent(const ReviewPromptRequestedEvent(game: .spy)),
    ).called(1);
  });

  test('no prompt, nothing logged', () async {
    when(() => requestReview(ReviewGame.sudoku)).thenAnswer((_) async => false);

    await finish(ReviewGame.sudoku);

    verifyNever(() => logAnalyticsEvent(any()));
  });
}
