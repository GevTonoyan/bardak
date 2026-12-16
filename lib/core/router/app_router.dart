import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/router/invite_links.dart';
import 'package:bardak/core/router/navigation_guards.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/bloc/alias_card_round_bloc/alias_card_round_bloc.dart';
import 'package:bardak/features/games/alias/alias_card_round/presentation/ui/alias_card_round_screen.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/ui/alias_language_select_screen.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/ui/alias_packs_screen.dart';
import 'package:bardak/features/games/alias/alias_rules/presentation/ui/alias_rules_screen.dart';
import 'package:bardak/features/games/alias/alias_session/domain/entities/alias_session_entity.dart';
import 'package:bardak/features/games/alias/alias_session/domain/entities/reviewed_word.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_round_review_bloc/alias_round_review_bloc.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/bloc/alias_session_bloc/alias_session_bloc.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_countdown_screen.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_round_overview_screen.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_round_review_screen.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_session_screen.dart';
import 'package:bardak/features/games/alias/alias_session/presentation/ui/alias_summary_screen.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/ui/alias_settings_screen.dart';
import 'package:bardak/features/games/alias/alias_single_word_round/presentation/bloc/alias_single_word_round_bloc/alias_single_word_round_bloc.dart';
import 'package:bardak/features/games/alias/alias_single_word_round/presentation/ui/alias_single_word_round_screen.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/ui/alias_team_setup_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/repositories/sea_battle_opponent_repository.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/fire_at_opponent_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/get_opponent_fleet_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/get_opponent_shot_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/leave_sea_battle_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/report_opponent_shot_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/usecases/watch_opponent_left_usecase.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/bloc/sea_battle_game_bloc.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/screens/sea_battle_game_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/screens/sea_battle_result_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/domain/entities/sea_battle_room_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/bloc/join_room/sea_battle_join_room_bloc.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/bloc/join_room/sea_battle_join_room_event.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/bloc/online_placement/sea_battle_online_placement_bloc.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/bloc/online_placement/sea_battle_online_placement_event.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/bloc/waiting_room/sea_battle_waiting_room_bloc.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/bloc/waiting_room/sea_battle_waiting_room_event.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/ui/sea_battle_join_room_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/presentation/ui/sea_battle_waiting_room_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_online/sea_battle_online_scope.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_placement/presentation/bloc/ship_placement_bloc.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_placement/presentation/ui/sea_battle_placement_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_rules/presentation/ui/sea_battle_rules_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_settings/presentation/ui/sea_battle_settings_screen.dart';
import 'package:bardak/features/games/spy/spy_packs/domain/entities/spy_pack_entity.dart';
import 'package:bardak/features/games/spy/spy_packs/presentation/ui/spy_language_select_screen.dart';
import 'package:bardak/features/games/spy/spy_packs/presentation/ui/spy_pack_editor_screen.dart';
import 'package:bardak/features/games/spy/spy_packs/presentation/ui/spy_packs_screen.dart';
import 'package:bardak/features/games/spy/spy_rules/presentation/ui/spy_rules_screen.dart';
import 'package:bardak/features/games/spy/spy_session/domain/entities/spy_session_entity.dart';
import 'package:bardak/features/games/spy/spy_session/presentation/ui/spy_interrogation_screen.dart';
import 'package:bardak/features/games/spy/spy_session/presentation/ui/spy_result_screen.dart';
import 'package:bardak/features/games/spy/spy_session/presentation/ui/spy_role_reveal_screen.dart';
import 'package:bardak/features/games/spy/spy_session/presentation/ui/spy_session_screen.dart';
import 'package:bardak/features/games/spy/spy_settings/presentation/ui/spy_settings_screen.dart';
import 'package:bardak/features/games/sudoku/sudoku_game/domain/usecases/get_saved_sudoku_game_usecase.dart';
import 'package:bardak/features/games/sudoku/sudoku_game/presentation/bloc/sudoku_bloc.dart';
import 'package:bardak/features/games/sudoku/sudoku_game/presentation/ui/screens/sudoku_game_over_screen.dart';
import 'package:bardak/features/games/sudoku/sudoku_game/presentation/ui/screens/sudoku_screen.dart';
import 'package:bardak/features/games/sudoku/sudoku_game/presentation/ui/screens/sudoku_win_screen.dart';
import 'package:bardak/features/games/sudoku/sudoku_rules/presentation/ui/sudoku_rules_screen.dart';
import 'package:bardak/features/games/sudoku/sudoku_settings/domain/usecases/get_sudoku_settings_usecase.dart';
import 'package:bardak/features/games/sudoku/sudoku_settings/presentation/ui/sudoku_settings_screen.dart';
import 'package:bardak/features/home/presentation/ui/home_screen.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:bardak/features/onboarding/presentation/ui/onboarding_screen.dart';
import 'package:bardak/features/settings/presentation/ui/settings_screen.dart';
import 'package:bardak/features/splash/presentation/splash_screen.dart';
import 'package:bardak/features/themes/presentation/ui/themes_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final aliasSessionNavigatorKey = GlobalKey<NavigatorState>();
final spySessionNavigatorKey = GlobalKey<NavigatorState>();

/// The app's router, created once in `main` by [createAppRouter].
late final GoRouter appRouter;

/// The app's router, opening on [initialLocation]: the splash screen, or
/// straight on the screen a link the app was opened with leads to.
GoRouter createAppRouter({required String initialLocation}) => GoRouter(
  initialLocation: initialLocation,
  navigatorKey: rootNavigatorKey,
  debugLogDiagnostics: kDebugMode,
  onEnter: guardNavigation,
  routes: [
    // Invite links (https://bardakgames.com/join/<code>) open here and
    // land on the join screen inside Sea Battle, so Back leads to its
    // settings and then home.
    GoRoute(path: inviteRoutePath, redirect: redirectInvite),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: SplashScreen.routePath,
      name: SplashScreen.routePath,
      // No transition: onboarding fades out to the same gradient first.
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: SplashScreen()),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: OnboardingScreen.routePath,
      name: OnboardingScreen.routePath,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: BlocProvider(
          create: (_) => sl<OnboardingBloc>(),
          child: const OnboardingScreen(),
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: HomeScreen.routePath,
      name: HomeScreen.routePath,
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const HomeScreen(),
          transitionDuration: const Duration(milliseconds: 1500),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        );
      },
      routes: [
        GoRoute(
          path: SettingsScreen.routePath,
          name: SettingsScreen.routePath,
          pageBuilder: (context, state) {
            return const SettingsScreen();
          },
        ),
        GoRoute(
          path: AliasRulesScreen.routePath,
          name: AliasRulesScreen.routePath,
          pageBuilder: (context, state) =>
              const MaterialPage(child: AliasRulesScreen()),
        ),
        GoRoute(
          path: SpyRulesScreen.routePath,
          name: SpyRulesScreen.routePath,
          pageBuilder: (context, state) =>
              const MaterialPage(child: SpyRulesScreen()),
        ),
        GoRoute(
          path: SudokuRulesScreen.routePath,
          name: SudokuRulesScreen.routePath,
          pageBuilder: (context, state) =>
              const MaterialPage(child: SudokuRulesScreen()),
        ),
        GoRoute(
          path: SeaBattleRulesScreen.routePath,
          name: SeaBattleRulesScreen.routePath,
          pageBuilder: (context, state) =>
              const MaterialPage(child: SeaBattleRulesScreen()),
        ),
        GoRoute(
          path: AliasSettingsScreen.routePath,
          name: AliasSettingsScreen.routePath,
          pageBuilder: (context, state) => const AliasSettingsScreen(),
          routes: [
            GoRoute(
              path: AliasTeamSetupScreen.routePath,
              name: AliasTeamSetupScreen.routePath,
              pageBuilder: (context, state) => const AliasTeamSetupScreen(),
              routes: [
                GoRoute(
                  path: AliasPacksScreen.routePath,
                  name: AliasPacksScreen.routePath,
                  routes: [
                    GoRoute(
                      path: AliasLanguageSelectScreen.routePath,
                      name: AliasLanguageSelectScreen.routePath,
                      pageBuilder: (context, state) =>
                          const AliasLanguageSelectScreen(),
                    ),
                  ],
                  pageBuilder: (context, state) =>
                      const MaterialPage(child: AliasPacksScreen()),
                ),
              ],
            ),
          ],
        ),

        GoRoute(
          path: SpySettingsScreen.routePath,
          name: SpySettingsScreen.routePath,
          pageBuilder: (context, state) => const SpySettingsScreen(),
          routes: [
            GoRoute(
              path: SpyPacksScreen.routePath,
              name: SpyPacksScreen.routePath,
              pageBuilder: (context, state) =>
                  const MaterialPage(child: SpyPacksScreen()),
              routes: [
                GoRoute(
                  path: SpyLanguageSelectScreen.routePath,
                  name: SpyLanguageSelectScreen.routePath,
                  pageBuilder: (context, state) =>
                      const SpyLanguageSelectScreen(),
                ),
                GoRoute(
                  path: SpyPackEditorScreen.routePath,
                  name: SpyPackEditorScreen.routePath,
                  pageBuilder: (context, state) => MaterialPage(
                    child: SpyPackEditorScreen(
                      initialPack: state.extra as SpyPackEntity?,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: ThemesScreen.routePath,
          name: ThemesScreen.routePath,
          pageBuilder: (context, state) =>
              const MaterialPage(child: ThemesScreen()),
        ),
        GoRoute(
          path: SeaBattleSettingsScreen.routePath,
          name: SeaBattleSettingsScreen.routePath,
          pageBuilder: (context, state) => const SeaBattleSettingsScreen(),
          routes: [
            GoRoute(
              path: SeaBattleJoinRoomScreen.routePath,
              name: SeaBattleJoinRoomScreen.routeName,
              pageBuilder: (context, state) {
                final code = state
                    .pathParameters[SeaBattleJoinRoomScreen.codeParameter]!;
                return MaterialPage(
                  child: BlocProvider(
                    create: (_) => SeaBattleJoinRoomBloc(
                      joinSeaBattleRoomUseCase: sl(),
                    )..add(JoinRoom(code)),
                    child: SeaBattleJoinRoomScreen(code: code),
                  ),
                );
              },
            ),
            GoRoute(
              path: SeaBattleWaitingRoomScreen.routePath,
              name: SeaBattleWaitingRoomScreen.routePath,
              pageBuilder: (context, state) => MaterialPage(
                child: BlocProvider(
                  create: (_) => SeaBattleWaitingRoomBloc(
                    createSeaBattleRoomUseCase: sl(),
                    watchSeaBattleRoomUseCase: sl(),
                    leaveSeaBattleRoomUseCase: sl(),
                  )..add(const CreateRoom()),
                  child: const SeaBattleWaitingRoomScreen(),
                ),
              ),
            ),
            GoRoute(
              path: SeaBattlePlacementScreen.routePath,
              name: SeaBattlePlacementScreen.routePath,
              pageBuilder: (context, state) {
                final args = state.extra! as SeaBattlePlacementArgs;
                final room = args.room;
                return MaterialPage(
                  child: MultiBlocProvider(
                    providers: [
                      BlocProvider(
                        create: (_) =>
                            ShipPlacementBloc(generateRandomFleetUseCase: sl()),
                      ),
                      // Online: getting ready together, and leaving.
                      if (room != null)
                        BlocProvider(
                          create: (_) => SeaBattleOnlinePlacementBloc(
                            room: room,
                            watchSeaBattleRoomUseCase: sl(),
                            markSeaBattleRoomReadyUseCase: sl(),
                            startSeaBattleRoomBattleUseCase: sl(),
                            leaveSeaBattleRoomUseCase: sl(),
                          )..add(const WatchRoom()),
                        ),
                    ],
                    child: SeaBattlePlacementScreen(args: args),
                  ),
                );
              },
            ),
            GoRoute(
              path: SeaBattleGameScreen.routePath,
              name: SeaBattleGameScreen.routePath,
              pageBuilder: (context, state) {
                final args = state.extra! as SeaBattleGameArgs;
                final room = args.room;
                return MaterialPage(
                  child: BlocProvider(
                    create: (_) {
                      // Made with the bloc, so it lives exactly as long as
                      // this battle.
                      final opponent = room == null
                          ? sl<SeaBattleOpponentRepository>(
                              param1: args.botDifficulty,
                            )
                          : sl<SeaBattleOpponentRepository>(
                              instanceName: onlineOpponentName,
                              param1: room.code,
                              param2: args.playerFleet,
                            );
                      return SeaBattleGameBloc(
                        playerFleet: args.playerFleet,
                        startSeaBattleUseCase: sl(),
                        fireAtOpponentUseCase: FireAtOpponentUseCase(opponent),
                        getOpponentShotUseCase: GetOpponentShotUseCase(
                          opponent,
                        ),
                        reportOpponentShotUseCase: ReportOpponentShotUseCase(
                          opponent,
                        ),
                        getOpponentFleetUseCase: GetOpponentFleetUseCase(
                          opponent,
                        ),
                        watchOpponentLeftUseCase: WatchOpponentLeftUseCase(
                          opponent,
                        ),
                        leaveSeaBattleUseCase: LeaveSeaBattleUseCase(opponent),
                        getRandomShotUseCase: sl(),
                        // Online the host has picked who fires first, and
                        // every shot is timed.
                        firstTurn: room?.firstTurn,
                        turnTimeLimit: room == null
                            ? null
                            : SeaBattleRoomEntity.turnTimeLimit,
                      );
                    },
                    child: SeaBattleGameScreen(args: args),
                  ),
                );
              },
            ),
            GoRoute(
              path: SeaBattleResultScreen.routePath,
              name: SeaBattleResultScreen.routePath,
              pageBuilder: (context, state) => MaterialPage(
                child: SeaBattleResultScreen(
                  args: state.extra! as SeaBattleResultArgs,
                ),
              ),
            ),
          ],
        ),
        GoRoute(
          path: SudokuSettingsScreen.routePath,
          name: SudokuSettingsScreen.routePath,
          pageBuilder: (context, state) => const SudokuSettingsScreen(),
          routes: [
            GoRoute(
              path: SudokuScreen.routePath,
              name: SudokuScreen.routePath,
              pageBuilder: (context, state) {
                final settings = sl<GetSudokuSettingsUseCase>()();
                // Resuming restores the saved snapshot; otherwise a fresh
                // puzzle is generated in the background by the bloc.
                final resume = state.extra == true;
                final savedGame = resume
                    ? sl<GetSavedSudokuGameUseCase>()()
                    : null;

                return MaterialPage(
                  child: BlocProvider(
                    create: (_) => SudokuBloc(
                      boardSize: settings.boardSize,
                      difficulty: settings.difficulty,
                      generateSudokuBoardUseCase: sl(),
                      updateSavedSudokuGameUseCase: sl(),
                      clearSavedSudokuGameUseCase: sl(),
                      recordSudokuWinUseCase: sl(),
                      getSudokuStatsUseCase: sl(),
                      savedGame: savedGame,
                    ),
                    child: const SudokuScreen(),
                  ),
                );
              },
              routes: [
                GoRoute(
                  path: SudokuWinScreen.routePath,
                  name: SudokuWinScreen.routePath,
                  pageBuilder: (context, state) => MaterialPage(
                    child: SudokuWinScreen(
                      args: state.extra! as SudokuWinArgs,
                    ),
                  ),
                ),
                GoRoute(
                  path: SudokuGameOverScreen.routePath,
                  name: SudokuGameOverScreen.routePath,
                  pageBuilder: (context, state) =>
                      const MaterialPage(child: SudokuGameOverScreen()),
                ),
              ],
            ),
          ],
        ),
        ShellRoute(
          navigatorKey: aliasSessionNavigatorKey,
          builder: (context, state, child) {
            final aliasSessionEntity = state.extra as AliasSessionEntity?;
            return AliasSessionScreen(
              aliasSessionEntity: aliasSessionEntity,
              child: child,
            );
          },
          routes: [
            GoRoute(
              path:
                  '${AliasSessionScreen.routePath}/${AliasRoundOverviewScreen.routePath}',
              name: AliasRoundOverviewScreen.routePath,
              pageBuilder: (context, state) =>
                  const MaterialPage(child: AliasRoundOverviewScreen()),
            ),
            GoRoute(
              path:
                  '${AliasSessionScreen.routePath}/${AliasCountdownScreen.routePath}',
              name: AliasCountdownScreen.routePath,
              pageBuilder: (context, state) =>
                  const MaterialPage(child: AliasCountdownScreen()),
            ),
            GoRoute(
              path:
                  '${AliasSessionScreen.routePath}/${AliasCardRoundScreen.routePath}',
              name: AliasCardRoundScreen.routePath,
              pageBuilder: (context, state) {
                final session = context.read<AliasSessionBloc>().state.session;

                return NoTransitionPage(
                  child: BlocProvider(
                    create: (_) => AliasCardRoundBloc(
                      words: session.remainingWords,
                      wordsPerCard: session.wordsPerCard,
                      soundEnabled: session.soundEnabled,
                    ),
                    child: AliasCardRoundScreen(
                      initialRoundDuration: session.roundDuration,
                    ),
                  ),
                );
              },
            ),
            GoRoute(
              path:
                  '${AliasSessionScreen.routePath}/${AliasSingleWordRoundScreen.routePath}',
              name: AliasSingleWordRoundScreen.routePath,
              pageBuilder: (context, state) {
                final session = context.read<AliasSessionBloc>().state.session;

                return NoTransitionPage(
                  child: BlocProvider(
                    create: (_) => AliasSingleWordRoundBloc(
                      words: session.remainingWords,
                      roundDuration: session.roundDuration,
                      allowSkipping: session.allowSkipping,
                      soundEnabled: session.soundEnabled,
                    ),
                    child: const AliasSingleWordRoundScreen(),
                  ),
                );
              },
            ),
            GoRoute(
              path:
                  '${AliasSessionScreen.routePath}/${AliasRoundReviewScreen.routePath}',
              name: AliasRoundReviewScreen.routePath,
              pageBuilder: (context, state) {
                final session = context.read<AliasSessionBloc>().state.session;
                final pending =
                    session.pendingReviewWords ?? const <ReviewedWord>[];
                return NoTransitionPage(
                  child: BlocProvider(
                    create: (_) => AliasRoundReviewBloc(
                      words: List<ReviewedWord>.from(pending),
                      aliasMode: session.aliasMode,
                      wordsPerCard: session.wordsPerCard,
                    ),
                    child: const AliasRoundReviewScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        ShellRoute(
          navigatorKey: spySessionNavigatorKey,
          builder: (context, state, child) {
            final spySession = state.extra as SpySessionEntity?;
            return SpySessionScreen(session: spySession, child: child);
          },
          routes: [
            GoRoute(
              path:
                  '${SpySessionScreen.routePath}/'
                  '${SpyRoleRevealScreen.routePath}',
              name: SpyRoleRevealScreen.routePath,
              pageBuilder: (context, state) =>
                  const MaterialPage(child: SpyRoleRevealScreen()),
            ),
            GoRoute(
              path:
                  '${SpySessionScreen.routePath}/'
                  '${SpyInterrogationScreen.routePath}',
              name: SpyInterrogationScreen.routePath,
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: SpyInterrogationScreen()),
            ),
          ],
        ),
        GoRoute(
          path: SpyResultScreen.routePath,
          name: SpyResultScreen.routePath,
          pageBuilder: (context, state) {
            final spySession = state.extra! as SpySessionEntity;
            return MaterialPage(child: SpyResultScreen(session: spySession));
          },
        ),
        GoRoute(
          path: AliasSummaryScreen.routePath,
          name: AliasSummaryScreen.routePath,
          pageBuilder: (context, state) {
            final winningTeamName = state.extra! as String;

            return MaterialPage(
              child: AliasSummaryScreen(winningTeamName: winningTeamName),
            );
          },
        ),
      ],
    ),
  ],
);
