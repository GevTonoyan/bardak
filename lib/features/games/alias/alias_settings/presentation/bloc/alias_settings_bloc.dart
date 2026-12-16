import 'package:bardak/features/games/alias/alias_settings/domain/usecases/get_alias_settings_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_allow_skipping_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_mode_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_points_to_win_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/usecases/update_alias_round_duration_usecase.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_event.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AliasSettingsBloc extends Bloc<AliasSettingsEvent, AliasSettingsState> {
  AliasSettingsBloc({
    required GetAliasSettingsUseCase getAliasSettingsUseCase,
    required this._updateAliasModeUseCase,
    required this._updateAliasRoundDurationUseCase,
    required this._updateAliasPointsToWinUseCase,
    required this._updateAliasAllowSkippingUseCase,
  }) : super(AliasSettingsState(aliasSettings: getAliasSettingsUseCase())) {
    on<ChangeAliasMode>(_onChangeAliasMode);
    on<ChangeRoundDuration>(_onChangeRoundDuration);
    on<ChangePointsToWin>(_onChangePointsToWin);
    on<ChangeAllowSkipping>(_onChangeAllowSkipping);
  }

  final UpdateAliasModeUseCase _updateAliasModeUseCase;
  final UpdateAliasRoundDurationUseCase _updateAliasRoundDurationUseCase;
  final UpdateAliasPointsToWinUseCase _updateAliasPointsToWinUseCase;
  final UpdateAliasAllowSkippingUseCase _updateAliasAllowSkippingUseCase;

  Future<void> _onChangeAliasMode(
    ChangeAliasMode event,
    Emitter<AliasSettingsState> emit,
  ) async {
    if (state.aliasSettings.aliasMode == event.aliasMode) return;

    final updated = state.aliasSettings.copyWith(aliasMode: event.aliasMode);
    emit(AliasSettingsState(aliasSettings: updated));

    await _updateAliasModeUseCase(event.aliasMode);
  }

  Future<void> _onChangeRoundDuration(
    ChangeRoundDuration event,
    Emitter<AliasSettingsState> emit,
  ) async {
    final updated = state.aliasSettings.copyWith(
      roundDuration: event.roundDuration,
    );
    emit(AliasSettingsState(aliasSettings: updated));

    await _updateAliasRoundDurationUseCase(event.roundDuration);
  }

  Future<void> _onChangePointsToWin(
    ChangePointsToWin event,
    Emitter<AliasSettingsState> emit,
  ) async {
    final updated = state.aliasSettings.copyWith(
      pointsToWin: event.pointsToWin,
    );
    emit(AliasSettingsState(aliasSettings: updated));

    await _updateAliasPointsToWinUseCase(event.pointsToWin);
  }

  Future<void> _onChangeAllowSkipping(
    ChangeAllowSkipping event,
    Emitter<AliasSettingsState> emit,
  ) async {
    final updated = state.aliasSettings.copyWith(
      allowSkipping: event.allowSkipping,
    );
    emit(AliasSettingsState(aliasSettings: updated));

    await _updateAliasAllowSkippingUseCase(allowSkipping: event.allowSkipping);
  }
}
