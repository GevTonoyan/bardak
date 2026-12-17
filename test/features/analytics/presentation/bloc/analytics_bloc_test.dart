import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:bardak/features/analytics/domain/usecases/log_analytics_event_usecase.dart';
import 'package:bardak/features/analytics/domain/usecases/log_game_end_usecase.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLogAnalyticsEventUseCase extends Mock
    implements LogAnalyticsEventUseCase {}

class _MockLogGameEndUseCase extends Mock implements LogGameEndUseCase {}

void main() {
  late _MockLogAnalyticsEventUseCase logAnalyticsEventUseCase;
  late _MockLogGameEndUseCase logGameEndUseCase;

  const quit = GameQuitEvent(game: .sudoku);
  const end = GameEndEvent(game: .sudoku, outcome: .won);

  setUpAll(() {
    registerFallbackValue(quit);
    registerFallbackValue(end);
  });

  setUp(() {
    logAnalyticsEventUseCase = _MockLogAnalyticsEventUseCase();
    logGameEndUseCase = _MockLogGameEndUseCase();
    when(() => logAnalyticsEventUseCase(any())).thenAnswer((_) async {});
    when(() => logGameEndUseCase(any())).thenAnswer((_) async {});
  });

  AnalyticsBloc build() => AnalyticsBloc(
    logAnalyticsEventUseCase: logAnalyticsEventUseCase,
    logGameEndUseCase: logGameEndUseCase,
  );

  blocTest<AnalyticsBloc, void>(
    'sends an event',
    build: build,
    act: (bloc) => bloc.add(const LogAnalytics(quit)),
    verify: (_) => verify(() => logAnalyticsEventUseCase(quit)).called(1),
  );

  blocTest<AnalyticsBloc, void>(
    "sends a game's end, which counts the player's games",
    build: build,
    act: (bloc) => bloc.add(const LogGameEnd(end)),
    verify: (_) {
      verify(() => logGameEndUseCase(end)).called(1);
      verifyNever(() => logAnalyticsEventUseCase(any()));
    },
  );
}
