import 'package:bardak/features/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:bardak/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl({required this._localDataSource});

  final OnboardingLocalDataSource _localDataSource;

  @override
  bool isOnboardingCompleted() => _localDataSource.isOnboardingCompleted();

  @override
  Future<void> completeOnboarding() => _localDataSource.completeOnboarding();
}
