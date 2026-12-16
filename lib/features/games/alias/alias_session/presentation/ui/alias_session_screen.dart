import 'dart:async';

import 'package:bardak/core/app_ui/widgets/show_confirm_sheet.dart';
import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_session_entity.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_bloc.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_state.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AliasSessionScreen extends StatefulWidget {
  const AliasSessionScreen({
    required this.aliasSessionEntity,
    required this.child,
    super.key,
  });

  final AliasSessionEntity? aliasSessionEntity;
  final Widget child;

  static const routePath = 'aliasSession';

  @override
  State<AliasSessionScreen> createState() => _AliasSessionScreenState();
}

class _AliasSessionScreenState extends State<AliasSessionScreen> {
  // GoRouter rebuilds the shell with a null `extra` when navigating between
  // round screens, so the first non-null session is cached for the shell's
  // lifetime.
  AliasSessionEntity? _cached;

  @override
  void initState() {
    super.initState();
    _cached = widget.aliasSessionEntity;
  }

  @override
  void didUpdateWidget(covariant AliasSessionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _cached ??= widget.aliasSessionEntity;
  }

  @override
  Widget build(BuildContext context) {
    final session = _cached;
    if (session == null) {
      return const Scaffold(
        body: Center(child: Text('Missing game session. Start a new game.')),
      );
    }

    return BlocProvider(
      create: (_) => AliasSessionBloc(initialSession: session),
      // Below the provider, so leaving can tell how far the game got.
      child: Builder(
        builder: (context) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            unawaited(
              showExitGameSheet(
                context: context,
                onConfirm: () {
                  final session = context
                      .read<AliasSessionBloc>()
                      .state
                      .session;
                  context.read<AnalyticsBloc>().add(
                    LogAnalytics(
                      GameQuitEvent(
                        game: .alias,
                        mode: session.aliasMode.name,
                        stage: 'round_${session.currentRoundIndex + 1}',
                      ),
                    ),
                  );
                  context.pop();
                },
              ),
            );
          },
          child: BlocListener<AliasSessionBloc, AliasSessionState>(
            listenWhen: (previous, current) =>
                !previous.session.isGameFinished &&
                current.session.isGameFinished,
            listener: (context, state) {
              final winningTeamIndex = state.session.winningTeamIndex;
              if (winningTeamIndex == null) return;

              context.read<AnalyticsBloc>().add(
                LogGameEnd(
                  GameEndEvent(
                    game: .alias,
                    mode: state.session.aliasMode.name,
                    outcome: .completed,
                  ),
                ),
              );
              context.goNamed(
                AliasSummaryScreen.routePath,
                extra: state.session.teams[winningTeamIndex].name,
              );
            },
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
