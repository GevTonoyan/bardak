import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';

/// Turns sending to analytics on or off. Never fails.
class UpdateAnalyticsEnabledUseCase {
  const UpdateAnalyticsEnabledUseCase(this._analyticsRepository);

  final AnalyticsRepository _analyticsRepository;

  Future<void> call({required bool isEnabled}) =>
      _analyticsRepository.updateAnalyticsEnabled(isEnabled: isEnabled);
}
