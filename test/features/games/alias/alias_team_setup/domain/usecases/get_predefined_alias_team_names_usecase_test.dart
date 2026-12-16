import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/games/alias/alias_team_setup/domain/repositories/alias_team_setup_repository.dart';
import 'package:bardak/features/games/alias/alias_team_setup/domain/usecases/get_predefined_alias_team_names_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAliasTeamSetupRepository extends Mock
    implements AliasTeamSetupRepository {}

void main() {
  test('returns the predefined names grouped by locale', () {
    final repository = _MockAliasTeamSetupRepository();
    final names = {
      AppLocale.en: {'Reds', 'Blues'},
      AppLocale.ru: {'Красные'},
    };
    when(repository.getPredefinedAliasTeamNames).thenReturn(names);

    expect(GetPredefinedAliasTeamNamesUseCase(repository)(), names);
  });
}
