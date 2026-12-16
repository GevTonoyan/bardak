import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/analytics/data/data_sources/analytics_remote_data_source.dart';
import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';

/// Swallows a failed send, and writes everything it sends to the debug log,
/// where it can be checked while sending is off in debug builds.
///
/// Only exceptions are swallowed: an invalid event name is an error in the
/// code, left to fail loudly.
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  const AnalyticsRepositoryImpl({required this._remoteDataSource});

  final AnalyticsRemoteDataSource _remoteDataSource;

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
