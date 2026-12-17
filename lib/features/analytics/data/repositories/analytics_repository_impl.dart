import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/analytics/data/data_sources/analytics_local_data_source.dart';
import 'package:bardak/features/analytics/data/data_sources/analytics_remote_data_source.dart';
import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';

/// Swallows a failed send, and writes everything it sends to the debug log,
/// where it can be checked while sending is off in debug builds.
///
/// Only exceptions are swallowed: an invalid event name is an error in the
/// code, left to fail loudly.
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  const AnalyticsRepositoryImpl({
    required this._remoteDataSource,
    required this._localDataSource,
  });

  final AnalyticsRemoteDataSource _remoteDataSource;
  final AnalyticsLocalDataSource _localDataSource;

  static const _appLanguageProperty = 'app_language';

  @override
  Future<void> logEvent(AnalyticsEvent event) => _send(
    'event ${event.name} ${event.parameters}',
    () => _remoteDataSource.logEvent(event.name, event.parameters),
  );

  @override
  Future<void> logScreenView(String screenName) => _send(
    'screen $screenName',
    () => _remoteDataSource.logScreenView(screenName),
  );

  @override
  Future<void> updateAnalyticsEnabled({required bool isEnabled}) => _send(
    isEnabled ? 'enabled' : 'disabled',
    () => _remoteDataSource.updateAnalyticsEnabled(isEnabled: isEnabled),
  );

  @override
  Future<void> updateAppLanguage(String languageCode) => _send(
    'user property $_appLanguageProperty $languageCode',
    () => _remoteDataSource.updateUserProperty(
      name: _appLanguageProperty,
      value: languageCode,
    ),
  );

  @override
  Future<int> recordGameFinished() async {
    try {
      final count = _localDataSource.getGamesFinished() + 1;
      await _localDataSource.updateGamesFinished(count);
      return count;
    } on Exception catch (error, stackTrace) {
      logger.warning(
        'Could not count the finished game',
        error: error,
        stackTrace: stackTrace,
      );
      return 0;
    }
  }

  Future<void> _send(String description, Future<void> Function() send) async {
    logger.debug('Analytics: $description');
    try {
      await send();
    } on Exception catch (error, stackTrace) {
      logger.warning(
        'Analytics failed: $description',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
