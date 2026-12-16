import 'package:bardak/features/games/alias/alias_team_setup/domain/usecases/get_predefined_alias_team_names_usecase.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_event.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AliasTeamSetupBloc
    extends Bloc<AliasTeamSetupEvent, AliasTeamSetupState> {
  AliasTeamSetupBloc({
    required GetPredefinedAliasTeamNamesUseCase
    getPredefinedAliasTeamNamesUseCase,
  }) : super(
         AliasTeamSetupState(
           teamNames: const [],
           predefinedTeamNames: getPredefinedAliasTeamNamesUseCase(),
         ),
       ) {
    on<SetTeamNames>(_onSetTeamNames);
  }

  void _onSetTeamNames(SetTeamNames event, Emitter<AliasTeamSetupState> emit) =>
      emit(state.copyWith(teamNames: event.teamNames));
}
