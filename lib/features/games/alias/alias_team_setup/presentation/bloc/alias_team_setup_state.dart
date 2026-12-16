import 'package:bardak/core/localizations/app_locale.dart';
import 'package:equatable/equatable.dart';

class AliasTeamSetupState extends Equatable {
  const AliasTeamSetupState({
    required this.teamNames,
    required this.predefinedTeamNames,
  });

  final List<String> teamNames;
  final Map<AppLocale, Set<String>> predefinedTeamNames;

  AliasTeamSetupState copyWith({
    List<String>? teamNames,
    Map<AppLocale, Set<String>>? predefinedTeamNames,
  }) {
    return AliasTeamSetupState(
      teamNames: teamNames ?? this.teamNames,
      predefinedTeamNames: predefinedTeamNames ?? this.predefinedTeamNames,
    );
  }

  @override
  List<Object?> get props => [teamNames, predefinedTeamNames];
}
