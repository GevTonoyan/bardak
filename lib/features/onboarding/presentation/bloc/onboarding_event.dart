import 'package:equatable/equatable.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

/// Marks onboarding as done, so it is not shown on later launches.
class CompleteOnboarding extends OnboardingEvent {
  const CompleteOnboarding();
}
