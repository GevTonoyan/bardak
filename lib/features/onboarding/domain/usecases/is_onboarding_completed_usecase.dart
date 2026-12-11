import 'package:bardak/features/onboarding/domain/repositories/onboarding_repository.dart';

class IsOnboardingCompletedUseCase {
  const IsOnboardingCompletedUseCase(this._onboardingRepository);

  final OnboardingRepository _onboardingRepository;

  bool call() => _onboardingRepository.isOnboardingCompleted();
}
