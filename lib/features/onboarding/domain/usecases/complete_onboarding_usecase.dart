import 'package:bardak/features/onboarding/domain/repositories/onboarding_repository.dart';

class CompleteOnboardingUseCase {
  const CompleteOnboardingUseCase(this._onboardingRepository);

  final OnboardingRepository _onboardingRepository;

  Future<void> call() => _onboardingRepository.completeOnboarding();
}
