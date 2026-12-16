import 'dart:async';

import 'package:bardak/core/app_ui/sounds/one_shot_sound.dart';
import 'package:bardak/core/app_ui/theme/text_styles/app_text_styles.dart';
import 'package:bardak/core/app_ui/widgets/screen_background.dart';
import 'package:bardak/core/extensions/state_extension.dart';
import 'package:bardak/core/generated/assets/assets.gen.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/ui/alias_card_round_screen.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_bloc.dart';
import 'package:bardak/features/games/alias/alias_single_word_round/presentation/ui/alias_single_word_round_screen.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AliasCountdownScreen extends StatefulWidget {
  const AliasCountdownScreen({super.key});

  static const routePath = 'aliasCountdown';

  @override
  State<AliasCountdownScreen> createState() => _AliasCountdownScreenState();
}

class _AliasCountdownScreenState extends State<AliasCountdownScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  int _count = 3;
  Timer? _countdownTimer;
  bool _soundEnabled = false;

  @override
  void initState() {
    super.initState();

    _soundEnabled = context.read<SettingsBloc>().state.appSettings.soundEnabled;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    unawaited(_startCountdown());
  }

  Future<void> _startCountdown() async {
    _controller
      ..reset()
      ..forward();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_count > 1) {
        setState(() => _count--);

        _controller
          ..reset()
          ..forward();
      } else {
        timer.cancel();
        _handleCountdownFinished();
      }
    });
  }

  void _handleCountdownFinished() {
    if (_soundEnabled) {
      unawaited(playOneShotSound(Assets.sounds.roundStart));
    }

    final aliasSessionBloc = context.read<AliasSessionBloc>();
    final aliasMode = aliasSessionBloc.state.session.aliasMode;

    final path = switch (aliasMode) {
      .card => AliasCardRoundScreen.routePath,
      .singleWord => AliasSingleWordRoundScreen.routePath,
    };
    context.pushReplacementNamed(path);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 100),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, anim) {
                  final scale = Tween<double>(
                    begin: 0.95,
                    end: 1,
                  ).animate(anim);
                  return FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(scale: scale, child: child),
                  );
                },
                child: Text(
                  '$_count',
                  key: ValueKey(_count),
                  style: typography.countdownNumber.withNumericFont,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
