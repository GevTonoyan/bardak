import 'package:bardak/features/analytics/domain/entities/analytics_event.dart';
import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';

/// Counts [AnalyticsEvent]s in analytics. Never fails, so it is safe to
/// call without awaiting.
class LogAnalyticsEventUseCase {
  const LogAnalyticsEventUseCase(this._analyticsRepository);

  final AnalyticsRepository _analyticsRepository;

  Future<void> call(AnalyticsEvent event) =>
      _analyticsRepository.logEvent(event);
}
