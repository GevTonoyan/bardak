import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/logging/app_logger.dart';
import 'package:bardak/core/logging/console_logger.dart';
import 'package:bardak/features/analytics/data/data_sources/analytics_remote_data_source.dart';
import 'package:bardak/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAnalyticsRemoteDataSource extends Mock
    implements AnalyticsRemoteDataSource {}

class _GameStarted extends AnalyticsEvent {
  const _GameStarted();

  @override
  String get name => 'game_started';

  @override
  Map<String, Object> get parameters => const {'game': 'sudoku'};
}

void main() {
  late _MockAnalyticsRemoteDataSource remoteDataSource;
  late AnalyticsRepositoryImpl repository;

  setUpAll(() {
    if (!sl.isRegistered<AppLogger>()) {
      sl.registerLazySingleton<AppLogger>(ConsoleLogger.new);
    }
  });

  setUp(() {
    remoteDataSource = _MockAnalyticsRemoteDataSource();
    repository = AnalyticsRepositoryImpl(remoteDataSource: remoteDataSource);
  });

  test("sends an event's name and parameters", () async {
    when(
      () => remoteDataSource.logEvent(any(), any()),
    ).thenAnswer((_) async {});

    await repository.logEvent(const _GameStarted());

    verify(
      () => remoteDataSource.logEvent('game_started', {'game': 'sudoku'}),
    ).called(1);
  });

  test('a failed send never reaches the caller', () async {
    when(
      () => remoteDataSource.logEvent(any(), any()),
    ).thenThrow(PlatformException(code: 'unavailable'));
    when(
      () => remoteDataSource.logScreenView(any()),
    ).thenThrow(PlatformException(code: 'unavailable'));
    when(
      () => remoteDataSource.updateAnalyticsEnabled(
        isEnabled: any(named: 'isEnabled'),
      ),
    ).thenThrow(PlatformException(code: 'unavailable'));

    await expectLater(repository.logEvent(const _GameStarted()), completes);
    await expectLater(repository.logScreenView('home'), completes);
    await expectLater(
      repository.updateAnalyticsEnabled(isEnabled: true),
      completes,
    );
  });

  test('an invalid event, an error in the code, still fails', () async {
    when(
      () => remoteDataSource.logEvent(any(), any()),
    ).thenThrow(ArgumentError('reserved name'));

    await expectLater(
      repository.logEvent(const _GameStarted()),
      throwsArgumentError,
    );
  });
}
