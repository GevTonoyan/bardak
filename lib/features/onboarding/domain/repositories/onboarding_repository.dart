/// Tracks whether the first-launch onboarding has been completed.
abstract interface class OnboardingRepository {
  bool isOnboardingCompleted();

  Future<void> completeOnboarding();
}
