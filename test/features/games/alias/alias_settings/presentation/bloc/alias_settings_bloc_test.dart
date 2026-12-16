import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/get_alias_settings_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_allow_skipping_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_mode_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_points_to_win_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_round_duration_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_bloc.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetAliasSettings extends Mock implements GetAliasSettingsUseCase {}

class _MockUpdateAliasMode extends Mock implements UpdateAliasModeUseCase {}

class _MockUpdateAliasRoundDuration extends Mock
    implements UpdateAliasRoundDurationUseCase {}

class _MockUpdateAliasPointsToWin extends Mock
    implements UpdateAliasPointsToWinUseCase {}

class _MockUpdateAliasAllowSkipping extends Mock
    implements UpdateAliasAllowSkippingUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(AliasMode.card);
  });

  late _MockGetAliasSettings getAliasSettings;
  late _MockUpdateAliasMode updateAliasMode;
  late _MockUpdateAliasRoundDuration updateAliasRoundDuration;
  late _MockUpdateAliasPointsToWin updateAliasPointsToWin;
  late _MockUpdateAliasAllowSkipping updateAliasAllowSkipping;

  setUp(() {
    getAliasSettings = _MockGetAliasSettings();
    updateAliasMode = _MockUpdateAliasMode();
    updateAliasRoundDuration = _MockUpdateAliasRoundDuration();
    updateAliasPointsToWin = _MockUpdateAliasPointsToWin();
    updateAliasAllowSkipping = _MockUpdateAliasAllowSkipping();
    when(getAliasSettings.call).thenReturn(const AliasSettingsEntity());
  });

  AliasSettingsBloc buildBloc() => AliasSettingsBloc(
    getAliasSettingsUseCase: getAliasSettings,
    updateAliasModeUseCase: updateAliasMode,
    updateAliasRoundDurationUseCase: updateAliasRoundDuration,
    updateAliasPointsToWinUseCase: updateAliasPointsToWin,
    updateAliasAllowSkippingUseCase: updateAliasAllowSkipping,
  );

  test('starts from the persisted settings', () {
    when(
      getAliasSettings.call,
    ).thenReturn(const AliasSettingsEntity(pointsToWin: 90));

    final bloc = buildBloc();
    addTearDown(bloc.close);

    expect(bloc.state.aliasSettings.pointsToWin, 90);
  });

  test('ChangeAliasMode applies and persists', () async {
    when(
      () => updateAliasMode(AliasMode.singleWord),
    ).thenAnswer((_) async => true);

    final bloc = buildBloc()..add(const ChangeAliasMode(AliasMode.singleWord));
    addTearDown(bloc.close);
    await pumpEventQueue();

    expect(bloc.state.aliasSettings.aliasMode, AliasMode.singleWord);
    verify(() => updateAliasMode(AliasMode.singleWord)).called(1);
  });

  test('ChangeAliasMode to the current mode is a no-op', () async {
    final bloc = buildBloc()..add(const ChangeAliasMode(AliasMode.card));
    addTearDown(bloc.close);
    await pumpEventQueue();

    verifyNever(() => updateAliasMode(any()));
  });

  test('ChangeRoundDuration applies and persists', () async {
    when(() => updateAliasRoundDuration(90)).thenAnswer((_) async => true);

    final bloc = buildBloc()..add(const ChangeRoundDuration(90));
    addTearDown(bloc.close);
    await pumpEventQueue();

    expect(bloc.state.aliasSettings.roundDuration, 90);
    verify(() => updateAliasRoundDuration(90)).called(1);
  });

  test('ChangePointsToWin applies and persists', () async {
    when(() => updateAliasPointsToWin(100)).thenAnswer((_) async => true);

    final bloc = buildBloc()..add(const ChangePointsToWin(100));
    addTearDown(bloc.close);
    await pumpEventQueue();

    expect(bloc.state.aliasSettings.pointsToWin, 100);
    verify(() => updateAliasPointsToWin(100)).called(1);
  });

  test('ChangeAllowSkipping applies and persists', () async {
    when(
      () => updateAliasAllowSkipping(allowSkipping: false),
    ).thenAnswer((_) async => true);

    final bloc = buildBloc()
      ..add(const ChangeAllowSkipping(allowSkipping: false));
    addTearDown(bloc.close);
    await pumpEventQueue();

    expect(bloc.state.aliasSettings.allowSkipping, isFalse);
    verify(() => updateAliasAllowSkipping(allowSkipping: false)).called(1);
  });
}
