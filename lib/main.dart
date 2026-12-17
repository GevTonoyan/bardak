import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:bardak/core/app_ui/theme/app_theme_builder.dart';
import 'package:bardak/core/app_ui/theme/app_theme_provider.dart';
import 'package:bardak/core/app_ui/theme/text_styles/app_text_styles.dart';
import 'package:bardak/core/di/di.dart';
import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/core/localizations/l10n/app_localizations.dart';
import 'package:bardak/core/logging/app_bloc_observer.dart';
import 'package:bardak/core/router/app_router.dart';
import 'package:bardak/core/router/invite_links.dart';
import 'package:bardak/features/analytics/domain/usecases/update_analytics_enabled_usecase.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:bardak/features/analytics/presentation/screen_view_tracker.dart';
import 'package:bardak/features/app_review/domain/usecases/record_app_opened_usecase.dart';
import 'package:bardak/features/app_review/presentation/cubit/in_app_review_cubit.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_bloc.dart';
import 'package:bardak/features/games/alias/alias_packs/presentation/bloc/alias_packs_event.dart';
import 'package:bardak/features/games/alias/alias_settings/presentation/bloc/alias_settings_bloc.dart';
import 'package:bardak/features/games/alias/alias_team_setup/presentation/bloc/alias_team_setup_bloc.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_settings/presentation/bloc/sea_battle_settings_bloc.dart';
import 'package:bardak/features/games/spy/spy_packs/presentation/bloc/spy_packs_bloc.dart';
import 'package:bardak/features/games/spy/spy_packs/presentation/bloc/spy_packs_event.dart';
import 'package:bardak/features/games/spy/spy_settings/presentation/bloc/spy_settings_bloc.dart';
import 'package:bardak/features/games/sudoku/sudoku_settings/presentation/bloc/sudoku_settings_bloc.dart';
import 'package:bardak/features/onboarding/domain/usecases/is_onboarding_completed_usecase.dart';
import 'package:bardak/features/onboarding/presentation/ui/onboarding_screen.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_event.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_state.dart';
import 'package:bardak/features/splash/presentation/splash_screen.dart';
import 'package:bardak/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/adapters.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Created first so the link that launched the app is not missed.
  final appLinks = AppLinks();
  // By default it is assets/, but our Assets lib already adds assets/
  AudioCache.instance = AudioCache(prefix: '');
  // Route sound effects through the ambient session so they obey the iOS
  // silent switch (the default `playback` category ignores it) and mix with
  // any background music instead of interrupting it. On Android the SFX play
  // on the media/game stream without stealing audio focus.
  await AudioPlayer.global.setAudioContext(
    AudioContext(
      iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      android: const AudioContextAndroid(
        contentType: AndroidContentType.sonification,
        usageType: AndroidUsageType.game,
        audioFocus: AndroidAudioFocus.none,
      ),
    ),
  );
  await SystemChrome.setPreferredOrientations([.portraitUp, .portraitDown]);
  // TODO(Gevorg): come up with nicer way to handle this
  // (add splash screen while loading dependencies)
  await injectDependencies();
  unawaited(sl<RecordAppOpenedUseCase>()());
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Off by default in the native configs: only release builds send, so
  // development never mixes into real players' numbers. To check events
  // in Firebase DebugView, run with --dart-define=ANALYTICS=true.
  unawaited(
    sl<UpdateAnalyticsEnabledUseCase>()(
      isEnabled: kReleaseMode || const bool.fromEnvironment('ANALYTICS'),
    ),
  );

  await Hive.initFlutter();

  Bloc.observer = const AppBlocObserver();

  // An invite link that launched the app opens straight on its screen.
  final initialLink = await appLinks.getInitialLink();
  appRouter = createAppRouter(
    initialLocation:
        initialLocationFor(initialLink) ??
        (sl<IsOnboardingCompletedUseCase>()()
            ? SplashScreen.routePath
            : OnboardingScreen.routePath),
  );
  // Listens for the app's whole life, so it is never cancelled.
  listenToInviteLinks(appRouter, appLinks: appLinks, initialLink: initialLink);
  // Tracks for the app's whole life, so it is never stopped.
  ScreenViewTracker(router: appRouter, logScreenViewUseCase: sl()).start();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          lazy: false,
          create: (_) => AliasPacksBloc(
            getAliasPacksUseCase: sl(),
            getFallbackAliasPacksUseCase: sl(),
            areAliasPacksCachedUseCase: sl(),
            downloadAliasPacksUseCase: sl(),
          )..add(const SyncAliasPacks()),
        ),
        // App-wide and stateless: it only relays "a game finished" to the
        // review use case, so a single lazy instance serves every game screen.
        BlocProvider(
          create: (_) => sl<InAppReviewCubit>(),
        ),
        BlocProvider(
          create: (_) => AnalyticsBloc(
            logAnalyticsEventUseCase: sl(),
            logGameEndUseCase: sl(),
          ),
        ),
        BlocProvider(
          create: (_) => SettingsBloc(
            getAppSettingsUseCase: sl(),
            updateLocaleUseCase: sl(),
            updateColorSchemeUseCase: sl(),
            updateSoundEnabledUseCase: sl(),
            openStoreListingUseCase: sl(),
            updateAnalyticsAppLanguageUseCase: sl(),
          )..add(const LoadAppSettings()),
        ),
        // TODO(GEVORG): make AliasTeamSetupBloc available only where needed,
        //  not for the whole tree
        BlocProvider(
          create: (_) =>
              AliasTeamSetupBloc(getPredefinedAliasTeamNamesUseCase: sl()),
        ),
        BlocProvider(
          create: (_) => AliasSettingsBloc(
            getAliasSettingsUseCase: sl(),
            updateAliasModeUseCase: sl(),
            updateAliasRoundDurationUseCase: sl(),
            updateAliasPointsToWinUseCase: sl(),
            updateAliasAllowSkippingUseCase: sl(),
          ),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => SpyPacksBloc(
            getSpyPacksUseCase: sl(),
            getFallbackSpyPacksUseCase: sl(),
            areSpyPacksCachedUseCase: sl(),
            downloadSpyPacksUseCase: sl(),
            drawSpySecretUseCase: sl(),
            getSpySettingsUseCase: sl(),
            getCustomSpyPacksUseCase: sl(),
            saveCustomSpyPackUseCase: sl(),
            deleteCustomSpyPackUseCase: sl(),
          )..add(const SyncSpyPacks()),
        ),
        BlocProvider(
          create: (_) => SpySettingsBloc(
            getSpySettingsUseCase: sl(),
            updatePlayerCountUseCase: sl(),
            updateSpyCountUseCase: sl(),
            updateSpyRoundDurationUseCase: sl(),
          ),
        ),
        BlocProvider(
          create: (_) => SudokuSettingsBloc(
            getSudokuSettingsUseCase: sl(),
            updateSudokuBoardSizeUseCase: sl(),
            updateSudokuDifficultyUseCase: sl(),
            hasSavedSudokuGameUseCase: sl(),
          ),
        ),
        BlocProvider(
          create: (_) => SeaBattleSettingsBloc(
            getSeaBattleSettingsUseCase: sl(),
            updateSeaBattleModeUseCase: sl(),
            updateSeaBattleBotDifficultyUseCase: sl(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final appColor = state.appSettings.colorScheme.colors;

        final themeData = AppThemeData(
          colors: appColor,
          typography: AppTextStyles(),
          themeData: buildAppTheme(AppTextStyles()),
        );

        return AppThemeProvider(
          data: themeData,
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: appRouter,
            title: 'Bardak',
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocale.supportedLocales,
            locale: state.appSettings.locale.locale,
            theme: themeData.themeData,
          ),
        );
      },
    );
  }
}
