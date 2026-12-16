import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/games/alias/alias_team_setup/domain/usecases/get_predefined_alias_team_names_usecase.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_bloc.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPredefinedAliasTeamNames extends Mock
    implements GetPredefinedAliasTeamNamesUseCase {}

void main() {
  late _MockGetPredefinedAliasTeamNames getPredefinedAliasTeamNames;

  setUp(() {
    getPredefinedAliasTeamNames = _MockGetPredefinedAliasTeamNames();
    when(getPredefinedAliasTeamNames.call).thenReturn({
      AppLocale.en: {'Reds', 'Blues'},
    });
  });

  test('starts with the predefined names and no teams', () {
    final bloc = AliasTeamSetupBloc(
      getPredefinedAliasTeamNamesUseCase: getPredefinedAliasTeamNames,
    );
    addTearDown(bloc.close);

    expect(bloc.state.teamNames, isEmpty);
    expect(bloc.state.predefinedTeamNames[AppLocale.en], {'Reds', 'Blues'});
  });

  test('SetTeamNames stores the chosen names', () async {
    final bloc = AliasTeamSetupBloc(
      getPredefinedAliasTeamNamesUseCase: getPredefinedAliasTeamNames,
    )..add(const SetTeamNames(['Alpha', 'Beta']));
    addTearDown(bloc.close);
    await pumpEventQueue();

    expect(bloc.state.teamNames, ['Alpha', 'Beta']);
  });
}
