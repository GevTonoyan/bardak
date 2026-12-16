import 'dart:async';
import 'dart:math';

import 'package:bardak/core/app_ui/widgets/app_button/app_button.dart';
import 'package:bardak/core/app_ui/widgets/app_icon.dart';
import 'package:bardak/core/app_ui/widgets/app_input_field.dart';
import 'package:bardak/core/app_ui/widgets/app_notification.dart';
import 'package:bardak/core/app_ui/widgets/app_spacings.dart';
import 'package:bardak/core/app_ui/widgets/bottom_sheet.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/core/extensions/state_extension.dart';
import 'package:bardak/core/generated/assets/assets.gen.dart';
import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/ui/alias_packs_screen.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_bloc.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AliasTeamSetupScreen extends Page<void> {
  const AliasTeamSetupScreen({super.key});

  static const routePath = 'aliasTeamSetup';
  static const _minTeamCount = 2;
  static const _maxTeamCount = 4;

  @override
  Route<void> createRoute(BuildContext context) {
    return buildAppBottomSheet<void>(
      context: context,
      settings: this,
      child: FullBottomSheet(
        titleBuilder: (context) => context.l10n.alias_teams,
        child: const _AliasTeamSetupBody(),
      ),
    );
  }
}

class _AliasTeamSetupBody extends StatefulWidget {
  const _AliasTeamSetupBody();

  @override
  State<_AliasTeamSetupBody> createState() => _AliasTeamSetupBodyState();
}

class _AliasTeamSetupBodyState extends State<_AliasTeamSetupBody> {
  late final List<TextEditingController> _teamControllers;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      final appLocale = AppLocale.fromString(context.locale.languageCode);
      final predefined =
          context
              .read<AliasTeamSetupBloc>()
              .state
              .predefinedTeamNames[appLocale] ??
          {};
      final firstName = _pickDefaultName(context, {}, predefined: predefined);
      final secondName = _pickDefaultName(
        context,
        {firstName},
        predefined: predefined,
      );
      _teamControllers = [
        TextEditingController(text: firstName),
        TextEditingController(text: secondName),
      ];
    }
  }

  @override
  void dispose() {
    for (final controller in _teamControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final bloc = context.read<AliasTeamSetupBloc>();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    height30,
                    Column(
                      children: [
                        for (int i = 0; i < _teamControllers.length; i++)
                          Padding(
                            padding: const .only(bottom: 20),
                            child: AppInputField(
                              controller: _teamControllers[i],
                              suffix:
                                  _teamControllers.length >
                                      AliasTeamSetupScreen._minTeamCount
                                  ? AppIcon(
                                      icon: Container(
                                        height: 4,
                                        width: 20,
                                        color: colors.white,
                                      ),
                                      onTap: () {
                                        setState(() {
                                          _teamControllers[i].dispose();
                                          _teamControllers.remove(
                                            _teamControllers[i],
                                          );
                                        });
                                      },
                                    )
                                  : null,
                            ),
                          ),
                      ],
                    ),
                    if (_teamControllers.length <
                        AliasTeamSetupScreen._maxTeamCount)
                      AppButton(
                        label: l10n.add,
                        color: colors.white20,
                        icon: Assets.icons.add.svg(),
                        onPressed: () {
                          setState(() {
                            _teamControllers.add(
                              TextEditingController(
                                text: _getNextDefaultName(),
                              ),
                            );
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            height20,
            AppButton(
              label: l10n.proceed,
              color: colors.green,
              onPressed: () {
                final teamNames = _teamControllers
                    .map((controller) => controller.text)
                    .toList();
                bloc.add(SetTeamNames(teamNames));

                if (teamNames.any((name) => name.isEmpty)) {
                  unawaited(
                    showAppNotification(
                      context,
                      icon: Icon(Icons.group_off_outlined, color: colors.white),
                      message: context.l10n.alias_error_empty_team_names,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                  return;
                } else {
                  unawaited(context.pushNamed(AliasPacksScreen.routePath));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getNextDefaultName() {
    final currentNames = _teamControllers.map((e) => e.text.trim()).toSet();
    final appLocale = AppLocale.fromString(context.locale.languageCode);
    final predefined =
        context
            .read<AliasTeamSetupBloc>()
            .state
            .predefinedTeamNames[appLocale] ??
        {};
    return _pickDefaultName(context, currentNames, predefined: predefined);
  }

  /// Picks a random unused name from [predefined] that is not in [taken].
  /// Falls back to "Team N" (where N = taken.length + 1) when exhausted.
  static String _pickDefaultName(
    BuildContext context,
    Set<String> taken, {
    Set<String> predefined = const {},
  }) {
    final available = predefined
        .where((name) => !taken.contains(name))
        .toList();

    if (available.isNotEmpty) {
      return available[Random().nextInt(available.length)];
    }

    return context.l10n.alias_team_with_count(taken.length + 1);
  }
}
