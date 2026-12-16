import 'dart:async';

import 'package:bardak/core/app_ui/widgets/app_button/app_button.dart';
import 'package:bardak/core/app_ui/widgets/app_button/app_stepper_button.dart';
import 'package:bardak/core/app_ui/widgets/app_button/app_switch_button.dart';
import 'package:bardak/core/app_ui/widgets/app_icon_button.dart';
import 'package:bardak/core/app_ui/widgets/app_spacings.dart';
import 'package:bardak/core/app_ui/widgets/bottom_sheet.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/features/games/alias/alias_rules/presentation/ui/alias_rules_screen.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_bloc.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_event.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/ui/alias_team_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AliasSettingsScreen extends Page<void> {
  const AliasSettingsScreen({super.key});

  static const routePath = 'aliasSettings';

  @override
  Route<void> createRoute(BuildContext context) {
    return buildAppBottomSheet<void>(
      context: context,
      settings: this,
      child: FullBottomSheet(
        titleBuilder: (context) => context.l10n.settings,
        trailing: AppIconButton.info(
          onTap: () => unawaited(context.pushNamed(AliasRulesScreen.routePath)),
        ),
        child: const _AliasSettingsBody(),
      ),
    );
  }
}

class _AliasSettingsBody extends StatelessWidget {
  const _AliasSettingsBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final l10n = context.l10n;

    final aliasSettingsBloc = context.watch<AliasSettingsBloc>();
    final aliasSettings = aliasSettingsBloc.state.aliasSettings;

    final aliasMode = aliasSettings.aliasMode;
    final roundDuration = aliasSettings.roundDuration;
    final pointsToWin = aliasSettings.pointsToWin;

    final canDecreaseRoundDuration = aliasSettings.canDecreaseRoundDuration;
    final canIncreaseRoundDuration = aliasSettings.canIncreaseRoundDuration;
    final canDecrementPointsToWin = aliasSettings.canDecreasePointsToWin;
    final canIncrementPointsToWin = aliasSettings.canIncreasePointsToWin;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  height30,
                  Text(
                    l10n.alias_mode,
                    style: typography.regular24,
                  ),
                  height20,
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: AppButton(
                          label: l10n.alias_mode_classic,
                          color: colors.white20,
                          isPressed: aliasMode == AliasMode.card,
                          pressedColor: colors.white,
                          pressedTextColor: colors.secondary,
                          onPressed: () => aliasSettingsBloc.add(
                            const ChangeAliasMode(AliasMode.card),
                          ),
                        ),
                      ),
                      Expanded(
                        child: AppButton(
                          label: l10n.alias_mode_one_word,
                          color: colors.white20,
                          isPressed: aliasMode == .singleWord,
                          pressedColor: colors.white,
                          pressedTextColor: colors.secondary,
                          onPressed: () => aliasSettingsBloc.add(
                            const ChangeAliasMode(.singleWord),
                          ),
                        ),
                      ),
                    ],
                  ),
                  height40,
                  Text(
                    l10n.settings_round_time,
                    style: typography.regular24,
                  ),
                  height20,
                  AppStepperButton(
                    label: l10n.unit_sec(roundDuration),
                    onDecrement: canDecreaseRoundDuration
                        ? () => aliasSettingsBloc.add(
                            ChangeRoundDuration(roundDuration - 5),
                          )
                        : null,
                    onIncrement: canIncreaseRoundDuration
                        ? () => aliasSettingsBloc.add(
                            ChangeRoundDuration(roundDuration + 5),
                          )
                        : null,
                  ),
                  height40,
                  Text(
                    l10n.alias_points_to_win,
                    style: typography.regular24,
                  ),
                  height20,
                  AppStepperButton(
                    label: l10n.unit_pts(pointsToWin),
                    onDecrement: canDecrementPointsToWin
                        ? () => aliasSettingsBloc.add(
                            ChangePointsToWin(pointsToWin - 5),
                          )
                        : null,
                    onIncrement: canIncrementPointsToWin
                        ? () => aliasSettingsBloc.add(
                            ChangePointsToWin(pointsToWin + 5),
                          )
                        : null,
                  ),
                  if (aliasMode == AliasMode.singleWord) ...[
                    height40,
                    AppSwitchButton(
                      label: l10n.alias_allow_skipping,
                      value: aliasSettings.allowSkipping,
                      onPressed: () => aliasSettingsBloc.add(
                        ChangeAllowSkipping(
                          allowSkipping: !aliasSettings.allowSkipping,
                        ),
                      ),
                      onChanged: (value) => aliasSettingsBloc.add(
                        ChangeAllowSkipping(allowSkipping: value),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          height20,
          AppButton(
            label: l10n.proceed,
            color: colors.green,
            onPressed: () =>
                unawaited(context.pushNamed(AliasTeamSetupScreen.routePath)),
          ),
        ],
      ),
    );
  }
}
