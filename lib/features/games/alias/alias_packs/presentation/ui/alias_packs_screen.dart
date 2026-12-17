import 'dart:async';

import 'package:bardak/core/app_ui/widgets/app_icon_button.dart';
import 'package:bardak/core/app_ui/widgets/app_notification.dart';
import 'package:bardak/core/app_ui/widgets/language_icon.dart';
import 'package:bardak/core/app_ui/widgets/screen_background.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/analytics/domain/entities/events/game_events.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_bloc.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_event.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_state.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/ui/alias_language_select_screen.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/ui/word_pack_item.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/ui/word_pack_mode_sheet.dart';
import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_session_entity.dart';
import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_team_entity.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_round_overview_screen.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_bloc.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_bloc.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AliasPacksScreen extends StatefulWidget {
  const AliasPacksScreen({super.key});

  static const routePath = 'aliasPacks';

  @override
  State<AliasPacksScreen> createState() => _AliasPacksScreenState();
}

class _AliasPacksScreenState extends State<AliasPacksScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<AliasPacksBloc>().add(
      LoadAliasPacks(context.locale.languageCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocale = AppLocale.fromString(context.locale.languageCode);

    return GradientBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const .only(left: 20, top: 20, right: 20),
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  AppIconButton.back(onTap: () => context.pop()),
                  LanguageIcon(
                    locale: appLocale,
                    size: 40,
                    onTap: () {
                      unawaited(
                        context.pushNamed(AliasLanguageSelectScreen.routePath),
                      );
                    },
                  ),
                ],
              ),
            ),
            BlocConsumer<AliasPacksBloc, AliasPacksState>(
              listenWhen: (_, current) => current is AliasPacksNotCached,
              listener: (context, state) {
                if (state is AliasPacksNotCached) {
                  unawaited(
                    showAppNotification(
                      context,
                      message: context.l10n.downloadWordsNetworkError,
                      icon: Icon(Icons.wifi_off, color: context.colors.white),
                      duration: const Duration(seconds: 4),
                    ),
                  );
                }
              },
              builder: (context, state) {
                return switch (state) {
                  AliasPacksInitial() => const SizedBox.shrink(),
                  AliasPacksLoaded(:final packs) => Expanded(
                    child: _Success(packs: packs),
                  ),
                  AliasPacksNotCached(fallbackPacks: final packs) => Expanded(
                    child: _Success(packs: packs, shouldDownload: true),
                  ),
                };
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.packs, this.shouldDownload = false});

  final List<AliasPackEntity> packs;
  final bool shouldDownload;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return ListView.separated(
      padding: .fromLTRB(20, 20, 20, 20 + bottomInset),
      itemCount: packs.length,
      itemBuilder: (context, index) {
        final pack = packs[index];

        return WordPackItem(
          name: pack.name,
          packWordsCount: pack.words.length,
          shouldDownload: shouldDownload,
          imageUrl: pack.image,
          imageBlurHash: pack.imageBlurHash,
          onTap: () {
            if (shouldDownload) {
              context.read<AliasPacksBloc>().add(
                DownloadAliasPacks(context.locale.languageCode),
              );
            } else {
              unawaited(_startGame(context, pack));
            }
          },
        );
      },
      separatorBuilder: (_, _) => const SizedBox(height: 14),
    );
  }

  /// Starts a game with [pack]. When the pack has easy words, first asks
  /// whether to play all or only easy words; packs without easy words start
  /// with all words.
  Future<void> _startGame(BuildContext context, AliasPackEntity pack) async {
    var easyMode = false;

    if (pack.hasEasyWords) {
      final choice = await showWordPackModeSheet(context: context, pack: pack);
      if (choice == null || !context.mounted) return;

      easyMode = choice;
    }

    final session = _buildAliasSessionEntity(
      context,
      pack,
      easyMode: easyMode,
    );
    context.read<AnalyticsBloc>().add(
      LogAnalytics(
        GameStartEvent.alias(
          mode: session.aliasMode.name,
          pack: pack.id,
          teams: session.teams.length,
          roundDuration: session.roundDuration,
          pointsToWin: session.pointsToWin,
        ),
      ),
    );
    context.goNamed(AliasRoundOverviewScreen.routePath, extra: session);
  }

  AliasSessionEntity _buildAliasSessionEntity(
    BuildContext context,
    AliasPackEntity pack, {
    required bool easyMode,
  }) {
    final appSettings = context.read<SettingsBloc>().state.appSettings;
    final aliasSettings = context.read<AliasSettingsBloc>().state.aliasSettings;
    final aliasTeamSetup = context.read<AliasTeamSetupBloc>().state;

    final words = List<String>.of(pack.wordsFor(easyMode: easyMode))..shuffle();

    return AliasSessionEntity(
      aliasMode: aliasSettings.aliasMode,
      teams: aliasTeamSetup.teamNames
          .map((teamName) => AliasTeamEntity(name: teamName))
          .toList(),
      roundDuration: aliasSettings.roundDuration,
      pointsToWin: aliasSettings.pointsToWin,
      soundEnabled: appSettings.soundEnabled,
      wordsPerCard: aliasSettings.wordsPerCard,
      allowSkipping: aliasSettings.allowSkipping,
      remainingWords: words,
    );
  }
}
