import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';

/// Records that the player opened a screen. Never fails.
class LogScreenViewUseCase {
  const LogScreenViewUseCase(this._analyticsRepository);

  final AnalyticsRepository _analyticsRepository;

  Future<void> call(String screenName) =>
      _analyticsRepository.logScreenView(screenName);
}
