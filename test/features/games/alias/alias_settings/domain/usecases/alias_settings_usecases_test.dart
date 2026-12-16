import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/repositories/alias_settings_repository.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/get_alias_settings_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_allow_skipping_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_mode_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_points_to_win_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_round_duration_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAliasSettingsRepository extends Mock
    implements AliasSettingsRepository {}

void main() {
  late _MockAliasSettingsRepository repository;

  setUp(() => repository = _MockAliasSettingsRepository());

  test('GetAliasSettingsUseCase returns the repository settings', () {
    const settings = AliasSettingsEntity(pointsToWin: 90);
    when(() => repository.getAliasSettings()).thenReturn(settings);

    expect(GetAliasSettingsUseCase(repository)(), settings);
  });

  test('UpdateAliasModeUseCase persists the mode', () async {
    when(
      () => repository.updateAliasMode(AliasMode.singleWord),
    ).thenAnswer((_) async => true);

    expect(
      await UpdateAliasModeUseCase(repository)(AliasMode.singleWord),
      isTrue,
    );
    verify(() => repository.updateAliasMode(AliasMode.singleWord)).called(1);
  });

  test('UpdateAliasRoundDurationUseCase persists the duration', () async {
    when(
      () => repository.updateAliasRoundDuration(90),
    ).thenAnswer((_) async => true);

    expect(await UpdateAliasRoundDurationUseCase(repository)(90), isTrue);
    verify(() => repository.updateAliasRoundDuration(90)).called(1);
  });

  test('UpdateAliasPointsToWinUseCase persists the target', () async {
    when(() => repository.updateAliasPointsToWin(100))
        .thenAnswer((_) async => true);

    expect(await UpdateAliasPointsToWinUseCase(repository)(100), isTrue);
    verify(() => repository.updateAliasPointsToWin(100)).called(1);
  });

  test('UpdateAliasAllowSkippingUseCase persists the flag', () async {
    when(
      () => repository.updateAliasAllowSkipping(allowSkipping: false),
    ).thenAnswer((_) async => true);

    expect(
      await UpdateAliasAllowSkippingUseCase(repository)(allowSkipping: false),
      isTrue,
    );
    verify(
      () => repository.updateAliasAllowSkipping(allowSkipping: false),
    ).called(1);
  });
}
