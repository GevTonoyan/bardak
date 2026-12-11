import 'package:bardak/features/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late OnboardingLocalDataSourceImpl dataSource;

  setUp(() async {
    SharedPreferences.setMockInitialValues(const {});
    preferences = await SharedPreferences.getInstance();
    dataSource = OnboardingLocalDataSourceImpl(preferences: preferences);
  });

  test('onboarding is not completed on a fresh install', () {
    expect(dataSource.isOnboardingCompleted(), isFalse);
  });

  test('completing onboarding stores the flag', () async {
    await dataSource.completeOnboarding();

    expect(preferences.getBool('onboarding_completed'), isTrue);
    expect(dataSource.isOnboardingCompleted(), isTrue);
  });

  test('a flag stored by an earlier launch is read back', () async {
    SharedPreferences.setMockInitialValues(const {
      'onboarding_completed': true,
    });
    final relaunched = OnboardingLocalDataSourceImpl(
      preferences: await SharedPreferences.getInstance(),
    );

    expect(relaunched.isOnboardingCompleted(), isTrue);
  });
}
