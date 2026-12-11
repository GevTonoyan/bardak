import 'package:bardak/features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({required this._completeOnboardingUseCase})
    : super(const OnboardingState(isCompleted: false)) {
    on<CompleteOnboarding>(_onCompleteOnboarding, transformer: droppable());
  }

  final CompleteOnboardingUseCase _completeOnboardingUseCase;

  Future<void> _onCompleteOnboarding(
    CompleteOnboarding event,
    Emitter<OnboardingState> emit,
  ) async {
    if (state.isCompleted) {
      return;
    }

    await _completeOnboardingUseCase();
    emit(const OnboardingState(isCompleted: true));
  }
}
