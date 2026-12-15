import 'dart:async';
import 'dart:math';

import 'package:bardak/core/app_ui/sounds/one_shot_sound.dart';
import 'package:bardak/core/app_ui/widgets/app_button/app_button.dart';
import 'package:bardak/core/app_ui/widgets/screen_background.dart';
import 'package:bardak/core/app_ui/widgets/text_with_border.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/core/generated/assets/assets.gen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/board_coordinate.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_board_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/widgets/battle_board.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/ui/sea_battle_waiting_room_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_placement/presentation/ui/sea_battle_placement_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_settings/domain/entities/sea_battle_bot_difficulty.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Arguments for [SeaBattleResultScreen].
class SeaBattleResultArgs {
  const SeaBattleResultArgs({
    required this.battle,
    this.botDifficulty,
    this.forfeit = false,
  });

  /// The finished battle.
  final SeaBattleEntity battle;

  /// The bot's level; null when the battle was online.
  final SeaBattleBotDifficulty? botDifficulty;

  /// The opponent left before the battle was decided.
  final bool forfeit;

  bool get isOnline => botDifficulty == null;
}

/// Shown when a battle ends: victory or defeat, and both boards as they
/// were left, side by side — after a defeat, where the opponent's
/// surviving ships were hiding.
class SeaBattleResultScreen extends StatefulWidget {
  const SeaBattleResultScreen({required this.args, super.key});

  static const routePath = 'seaBattleResult';

  final SeaBattleResultArgs args;

  @override
  State<SeaBattleResultScreen> createState() => _SeaBattleResultScreenState();
}

class _SeaBattleResultScreenState extends State<SeaBattleResultScreen> {
  late final ConfettiController _confetti = ConfettiController(
    duration: const Duration(seconds: 6),
  );

  /// The opponent's board first, the player's second. A defeat opens on
  /// the opponent's, to see where their ships were; a victory on the
  /// player's, to see what survived.
  late final PageController _boards = PageController(
    initialPage: _isVictory ? 1 : 0,
  );

  bool get _isVictory =>
      widget.args.forfeit || widget.args.battle.winner == .player;

  @override
  void initState() {
    super.initState();
    if (!_isVictory) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confetti.play();

      final soundEnabled = context
          .read<SettingsBloc>()
          .state
          .appSettings
          .soundEnabled;
      if (soundEnabled) unawaited(playOneShotSound(Assets.sounds.winner));
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    _boards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final args = widget.args;
    final battle = args.battle;

    return Material(
      child: Stack(
        children: [
          GradientBackground(child: Container()),
          Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const .only(top: 16),
                    child: Column(
                      children: [
                        TextWithBorder(
                          _isVictory
                              ? l10n.sea_battle_victory
                              : l10n.sea_battle_defeat,
                          style: context.typography.regular38,
                          textAlign: .center,
                        ),
                        const SizedBox(height: 16),
                        // The opponent who left never revealed a fleet:
                        // only the player's board, and why they won.
                        if (args.forfeit) ...[
                          Text(
                            l10n.sea_battle_forfeit_subtitle,
                            textAlign: .center,
                            style: context.typography.regular20.copyWith(
                              color: context.colors.white,
                            ),
                          ),
                          Expanded(
                            child: _BoardPage(
                              board: battle.playerBoard,
                              isOwnBoard: true,
                            ),
                          ),
                        ] else ...[
                          _BoardSwitch(boards: _boards),
                          Expanded(
                            child: PageView(
                              controller: _boards,
                              children: [
                                _BoardPage(
                                  board: battle.opponentBoard,
                                  isOwnBoard: false,
                                ),
                                _BoardPage(
                                  board: battle.playerBoard,
                                  isOwnBoard: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              _ResultActions(isOnline: args.isOnline),
            ],
          ),
          Align(
            alignment: .topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirection: pi / 2,
              blastDirectionality: .explosive,
              maxBlastForce: 15,
              emissionFrequency: 0.05,
              numberOfParticles: 75,
            ),
          ),
        ],
      ),
    );
  }
}

/// Two tabs over the [boards], with a highlight that follows them as they
/// slide, finger included.
class _BoardSwitch extends StatelessWidget {
  const _BoardSwitch({required this.boards});

  final PageController boards;

  /// Room for the labels on a phone; no wider on a tablet.
  static const _maxWidth = 480.0;
  static const _slide = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Padding(
      padding: const .symmetric(horizontal: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Container(
          padding: const .all(4),
          decoration: BoxDecoration(
            color: colors.secondary,
            borderRadius: .circular(24),
            border: .all(color: colors.white30),
          ),
          child: AnimatedBuilder(
            animation: boards,
            builder: (context, _) {
              // The page shown, in between while sliding.
              final page = boards.hasClients && boards.position.haveDimensions
                  ? boards.page!
                  : boards.initialPage.toDouble();

              return Stack(
                children: [
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment(page * 2 - 1, 0),
                      child: FractionallySizedBox(
                        widthFactor: 0.5,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.white20,
                            borderRadius: .circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final (index, label) in [
                        l10n.sea_battle_tab_enemy,
                        l10n.sea_battle_tab_you,
                      ].indexed)
                        _BoardTab(
                          label: label,
                          // Fully lit on its own board, dimmer the
                          // further away.
                          highlight: 1 - (page - index).abs().clamp(0, 1),
                          onTap: () => boards.animateToPage(
                            index,
                            duration: _slide,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BoardTab extends StatelessWidget {
  const _BoardTab({
    required this.label,
    required this.highlight,
    required this.onTap,
  });

  final String label;

  /// How much this tab is the one shown, from 0 to 1.
  final double highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Expanded(
      child: Semantics(
        button: true,
        selected: highlight == 1,
        child: GestureDetector(
          behavior: .opaque,
          onTap: onTap,
          child: Padding(
            padding: const .symmetric(horizontal: 12, vertical: 8),
            // A label too long for its tab shrinks rather than being cut.
            child: FittedBox(
              fit: .scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: context.typography.regular18.copyWith(
                  color: Color.lerp(colors.white50, colors.white, highlight),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One side's board, as large as fits. The opponent's shows their
/// surviving ships popping up, or says they could not be loaded.
///
/// Kept alive once seen, so the ships pop up only the first time.
class _BoardPage extends StatefulWidget {
  const _BoardPage({required this.board, required this.isOwnBoard});

  final SeaBattleBoardEntity board;
  final bool isOwnBoard;

  @override
  State<_BoardPage> createState() => _BoardPageState();
}

class _BoardPageState extends State<_BoardPage>
    with AutomaticKeepAliveClientMixin {
  static const _noteHeight = 32.0;
  static const _padding = 16.0;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final board = widget.board;
    // Their surviving ships are unknown only when the reveal failed.
    final isFleetUnknown = board.fleet == null && !board.isDefeated;

    return Padding(
      padding: const .all(_padding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = min(
            constraints.maxWidth,
            constraints.maxHeight - (isFleetUnknown ? _noteHeight : 0),
          );
          final cellSize = (side / BoardCoordinate.boardSize).floorToDouble();

          return Column(
            mainAxisAlignment: .center,
            children: [
              BattleBoard(
                board: board,
                cellSize: cellSize,
                isOwnBoard: widget.isOwnBoard,
                revealsAfloat: !widget.isOwnBoard,
              ),
              if (isFleetUnknown)
                SizedBox(
                  height: _noteHeight,
                  child: Center(
                    child: Text(
                      context.l10n.sea_battle_fleet_unknown,
                      style: context.typography.bodyMedium.copyWith(
                        color: context.colors.white50,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Play again, or back to the settings.
class _ResultActions extends StatelessWidget {
  const _ResultActions({required this.isOnline});

  final bool isOnline;

  /// The jagged edge, the padding and both buttons.
  static const _height = 230.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return SizedBox(
      height: _height + MediaQuery.paddingOf(context).bottom,
      child: ShadowBackground(
        child: Padding(
          padding: const .fromLTRB(20, 12, 20, 16),
          child: Column(
            spacing: 16,
            children: [
              AppButton(
                label: l10n.play_again,
                color: colors.green,
                // A fresh, empty board for the next battle; online, a new
                // room to invite a friend to.
                onPressed: () => isOnline
                    ? context.pushReplacementNamed(
                        SeaBattleWaitingRoomScreen.routePath,
                      )
                    : context.pushReplacementNamed(
                        SeaBattlePlacementScreen.routePath,
                        extra: const SeaBattlePlacementArgs(mode: .solo),
                      ),
              ),
              AppButton(
                label: l10n.proceed,
                color: colors.white20,
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
