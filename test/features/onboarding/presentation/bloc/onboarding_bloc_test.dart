import 'package:bardak/features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCompleteOnboarding extends Mock
    implements CompleteOnboardingUseCase {}

void main() {
  late _MockCompleteOnboarding completeOnboarding;

  setUp(() {
    completeOnboarding = _MockCompleteOnboarding();
    when(completeOnboarding.call).thenAnswer((_) async {});
  });

  OnboardingBloc buildBloc() =>
      OnboardingBloc(completeOnboardingUseCase: completeOnboarding);

  test('starts not completed', () {
    final bloc = buildBloc();
    addTearDown(bloc.close);

    expect(bloc.state, const OnboardingState(isCompleted: false));
  });

  blocTest<OnboardingBloc, OnboardingState>(
    'CompleteOnboarding persists once and emits completed',
    build: buildBloc,
    act: (bloc) => bloc
      ..add(const CompleteOnboarding())
      ..add(const CompleteOnboarding()),
    expect: () => const [OnboardingState(isCompleted: true)],
    verify: (_) => verify(completeOnboarding.call).called(1),
  );
}
