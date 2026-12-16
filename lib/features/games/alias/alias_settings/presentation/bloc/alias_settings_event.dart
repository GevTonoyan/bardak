import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:equatable/equatable.dart';

sealed class AliasSettingsEvent extends Equatable {
  const AliasSettingsEvent();

  @override
  List<Object?> get props => [];
}

class ChangeAliasMode extends AliasSettingsEvent {
  const ChangeAliasMode(this.aliasMode);

  final AliasMode aliasMode;

  @override
  List<Object?> get props => [aliasMode];
}

class ChangeRoundDuration extends AliasSettingsEvent {
  const ChangeRoundDuration(this.roundDuration);

  final int roundDuration;

  @override
  List<Object?> get props => [roundDuration];
}

class ChangePointsToWin extends AliasSettingsEvent {
  const ChangePointsToWin(this.pointsToWin);

  final int pointsToWin;

  @override
  List<Object?> get props => [pointsToWin];
}

class ChangeAllowSkipping extends AliasSettingsEvent {
  const ChangeAllowSkipping({required this.allowSkipping});

  final bool allowSkipping;

  @override
  List<Object?> get props => [allowSkipping];
}
