import 'package:shared_preferences/shared_preferences.dart';

abstract interface class OnboardingLocalDataSource {
  bool isOnboardingCompleted();

  Future<void> completeOnboarding();
}

class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  const OnboardingLocalDataSourceImpl({required this._preferences});

  static const _onboardingCompletedKey = 'onboarding_completed';

  final SharedPreferences _preferences;

  @override
  bool isOnboardingCompleted() =>
      _preferences.getBool(_onboardingCompletedKey) ?? false;

  @override
  Future<void> completeOnboarding() async {
    await _preferences.setBool(_onboardingCompletedKey, true);
  }
}
