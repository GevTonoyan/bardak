import 'package:bardak/features/analytics/domain/repositories/analytics_repository.dart';

/// Records the language the app is shown in. Never fails.
class UpdateAnalyticsAppLanguageUseCase {
  const UpdateAnalyticsAppLanguageUseCase(this._analyticsRepository);

  final AnalyticsRepository _analyticsRepository;

  Future<void> call(String languageCode) =>
      _analyticsRepository.updateAppLanguage(languageCode);
}
