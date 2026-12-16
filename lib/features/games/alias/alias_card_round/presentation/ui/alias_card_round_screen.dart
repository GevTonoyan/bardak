import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:bardak/core/app_ui/widgets/flip_card.dart';
import 'package:bardak/core/app_ui/widgets/round_header.dart';
import 'package:bardak/core/app_ui/widgets/screen_background.dart';
import 'package:bardak/core/generated/assets/assets.gen.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/bloc/alias_card_round_bloc/alias_card_round_bloc.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/bloc/alias_card_round_bloc/alias_card_round_event.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/bloc/alias_card_round_bloc/alias_card_round_state.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/ui/widgets/multiple_words_card.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_bloc.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_event.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_round_overview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AliasCardRoundScreen extends StatefulWidget {
  const AliasCardRoundScreen({required this.initialRoundDuration, super.key});

  static const routePath = 'aliasCardRound';

  final int initialRoundDuration;

  @override
  State<AliasCardRoundScreen> createState() => _AliasCardRoundScreenState();
}

class _AliasCardRoundScreenState extends State<AliasCardRoundScreen> {
  bool _isPaused = false;
  late final AudioPlayer _audioPlayer;
  final _roundHeaderKey = GlobalKey<RoundHeaderState>();

  void _resumeFromPause() {
    setState(() => _isPaused = false);
    _roundHeaderKey.currentState?.resume();
  }

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    unawaited(_audioPlayer.setPlayerMode(PlayerMode.lowLatency));
  }

  @override
  void dispose() {
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AliasCardRoundBloc, AliasCardRoundState>(
      // Only the transition into completed counts: FinishRound advances the
      // team rotation, so firing it twice would skip a team.
      listenWhen: (previous, current) =>
          !previous.completed && current.completed,
      listener: (context, state) {
        if (state.completed) {
          final reviewedWords = state.wordsToReview();
          context.read<AliasSessionBloc>().add(
            FinishRound(reviewedWords: reviewedWords),
          );

          context.pushReplacementNamed(AliasRoundOverviewScreen.routePath);
        }
      },
      builder: (context, state) {
        final bloc = context.read<AliasCardRoundBloc>();
        final state = context.read<AliasCardRoundBloc>().state;

        return PopScope(
          canPop: false,
          child: GradientBackground(
            child: Column(
              children: [
                SafeArea(
                  child: RoundHeader(
                    key: _roundHeaderKey,
                    initialRoundDuration: widget.initialRoundDuration,
                    isSoundEnabled: state.soundEnabled,
                    onRoundComplete: () {
                      context.read<AliasCardRoundBloc>().add(
                        const CompleteRound(),
                      );
                    },
                    onPauseChanged: (paused) =>
                        setState(() => _isPaused = paused),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const .symmetric(horizontal: 30),
                      child: FlipCard(
                        isFlipped: _isPaused,
                        front: IgnorePointer(
                          ignoring: _isPaused,
                          child: MultipleWordsCard(
                            words: bloc.state.visible,
                            guessed: state.guessed,
                            onTap: ({required selected, required word}) async {
                              bloc.add(
                                ToggleWord(
                                  isSelected: selected,
                                  word: word,
                                ),
                              );
                              if (state.soundEnabled) {
                                final soundPath = selected
                                    ? Assets.sounds.check
                                    : Assets.sounds.uncheck;

                                await _audioPlayer.stop();
                                unawaited(
                                  _audioPlayer.play(AssetSource(soundPath)),
                                );
                              }
                            },
                          ),
                        ),
                        back: MultipleWordsCardBack(
                          onTap: _resumeFromPause,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 200,
                  child: ShadowBackground(child: SizedBox.shrink()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
