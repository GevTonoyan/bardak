import 'package:equatable/equatable.dart';

class OnboardingState extends Equatable {
  const OnboardingState({required this.isCompleted});

  final bool isCompleted;

  @override
  List<Object?> get props => [isCompleted];
}
