import 'package:equatable/equatable.dart';

sealed class AliasTeamSetupEvent extends Equatable {
  const AliasTeamSetupEvent();

  @override
  List<Object?> get props => [];
}

/// Replaces the team names for the current match.
class SetTeamNames extends AliasTeamSetupEvent {
  const SetTeamNames(this.teamNames);

  final List<String> teamNames;

  @override
  List<Object?> get props => [teamNames];
}
