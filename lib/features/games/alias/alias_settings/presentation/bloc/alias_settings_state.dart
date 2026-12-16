import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_settings_entity.dart';
import 'package:equatable/equatable.dart';

class AliasSettingsState extends Equatable {
  const AliasSettingsState({required this.aliasSettings});

  final AliasSettingsEntity aliasSettings;

  @override
  List<Object?> get props => [aliasSettings];
}
