import 'package:bardak/core/di/di.dart';
import 'package:bardak/features/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:bardak/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:bardak/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:bardak/features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import 'package:bardak/features/onboarding/domain/usecases/is_onboarding_completed_usecase.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_bloc.dart';

void injectOnboardingScope() {
  if (sl.isRegistered<OnboardingRepository>()) {
    return;
  }

  sl
    ..registerFactory<OnboardingBloc>(
      () => OnboardingBloc(completeOnboardingUseCase: sl()),
    )
    ..registerLazySingleton<IsOnboardingCompletedUseCase>(
      () => IsOnboardingCompletedUseCase(sl()),
    )
    ..registerLazySingleton<CompleteOnboardingUseCase>(
      () => CompleteOnboardingUseCase(sl()),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSourceImpl(preferences: sl()),
    );
}
