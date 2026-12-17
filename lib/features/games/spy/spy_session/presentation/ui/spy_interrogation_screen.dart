import 'package:bardak/core/app_ui/widgets/app_button/app_button.dart';
import 'package:bardak/core/app_ui/widgets/round_header.dart';
import 'package:bardak/core/app_ui/widgets/screen_background.dart';
import 'package:bardak/core/app_ui/widgets/show_confirm_sheet.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:bardak/features/games/spy/spy_session/presentation/bloc/spy_session_bloc.dart';
import 'package:bardak/features/games/spy/spy_session/presentation/ui/spy_result_screen.dart';
import 'package:bardak/features/home/presentation/ui/home_screen.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The questioning phase: players take turns asking questions to find the
/// spy while the round timer counts down in the header.
class SpyInterrogationScreen extends StatelessWidget {
  const SpyInterrogationScreen({super.key});

  static const routePath = 'spyInterrogation';

  /// Ends the round, [isTimeUp] when the timer ran out rather than the
  /// players stopping it.
  void _finishGame(BuildContext context, {required bool isTimeUp}) {
    final session = context.read<SpySessionBloc>().state.session;
    context.read<AnalyticsBloc>().add(
      LogGameEnd(
        GameEndEvent(game: .spy, outcome: isTimeUp ? .timeUp : .stopped),
      ),
    );
    context.goNamed(SpyResultScreen.routePath, extra: session);
  }

  /// The header X abandons the game without revealing anything — the same
  /// semantics as the X on the result screen and the back gesture.
  Future<void> _confirmExitGame(BuildContext context) async {
    await showExitGameSheet(
      context: context,
      onConfirm: () {
        context.read<AnalyticsBloc>().add(
          const LogAnalytics(GameQuitEvent(game: .spy, stage: 'interrogation')),
        );
        context.goNamed(HomeScreen.routePath);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final typography = context.typography;

    final session = context.read<SpySessionBloc>().state.session;
    final soundEnabled = context
        .read<SettingsBloc>()
        .state
        .appSettings
        .soundEnabled;

    return GradientBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            RoundHeader(
              initialRoundDuration: session.roundDuration,
              isSoundEnabled: soundEnabled,
              onRoundComplete: () => _finishGame(context, isTimeUp: true),
              onPauseChanged: (_) {},
              formatTimerAsMinutes: true,
              // Spy rounds run for minutes, so warn earlier than alias.
              timerOrangeBelow: 60,
              timerRedBelow: 15,
              onClosePressed: () => _confirmExitGame(context),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const .symmetric(horizontal: 40),
                  child: Text(
                    l10n.spy_find_the_spy,
                    textAlign: .center,
                    style: typography.regular24.copyWith(
                      color: colors.white50,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 200,
              child: ShadowBackground(
                child: Padding(
                  padding: const .all(20),
                  child: AppButton(
                    label: l10n.round_stop_confirm,
                    color: colors.red,
                    onPressed: () => _finishGame(context, isTimeUp: false),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
