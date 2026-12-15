import 'dart:math';

import 'package:bardak/core/app_ui/theme/app_theme_builder.dart';
import 'package:bardak/core/app_ui/theme/app_theme_provider.dart';
import 'package:bardak/core/app_ui/theme/colors/app_color_scheme.dart';
import 'package:bardak/core/app_ui/theme/text_styles/app_text_styles.dart';
import 'package:bardak/core/app_ui/widgets/text_with_border.dart';
import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/core/localizations/l10n/app_localizations.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/board_coordinate.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/fleet_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_board_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/ship_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/screens/sea_battle_result_screen.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/widgets/battle_board.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/widgets/ship_view.dart';
import 'package:bardak/features/settings/domain/entities/app_settings_entity.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_event.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

void main() {
  final playerFleet = FleetEntity.random(Random(1));
  final opponentFleet = FleetEntity.random(Random(2));

  ShipEntity largest(FleetEntity fleet) =>
      fleet.ships.firstWhere((ship) => ship.length == 4);

  /// A board with [fleet] after [cells] were shot at, then each of [sunk]
  /// sunk.
  SeaBattleBoardEntity shotAt(
    FleetEntity fleet, {
    Iterable<ShipEntity> sunk = const [],
    Iterable<BoardCoordinate> cells = const [],
  }) {
    var board = SeaBattleBoardEntity(fleet: fleet);
    for (final cell in [...cells, for (final ship in sunk) ...ship.cells]) {
      (board, _) = board.shoot(cell);
    }
    return board;
  }

  /// A battle the player lost, their opponent's [survivors] afloat.
  SeaBattleEntity lostBattle(List<ShipEntity> survivors) => SeaBattleEntity(
    playerBoard: shotAt(playerFleet, sunk: playerFleet.ships),
    opponentBoard: shotAt(
      opponentFleet,
      sunk: opponentFleet.ships.where((ship) => !survivors.contains(ship)),
      // A first hit on the largest survivor, so one of its cells is down.
      cells: [survivors.first.cells.first],
    ),
    turn: .opponent,
  );

  /// A battle the player won, after losing [lost] ships.
  SeaBattleEntity wonBattle({int lost = 0}) => SeaBattleEntity(
    playerBoard: shotAt(playerFleet, sunk: playerFleet.ships.take(lost)),
    opponentBoard: shotAt(opponentFleet, sunk: opponentFleet.ships),
    turn: .player,
  );

  Future<void> pumpResult(
    WidgetTester tester,
    SeaBattleResultArgs args,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final settings = _MockSettingsBloc();
    when(() => settings.state).thenReturn(
      SettingsState(
        appSettings: AppSettingsEntity.defaultSettings().copyWith(
          soundEnabled: false,
        ),
      ),
    );

    final themeData = AppThemeData(
      colors: AppColorScheme.main.colors,
      typography: AppTextStyles(),
      themeData: buildAppTheme(AppTextStyles()),
    );

    await tester.pumpWidget(
      AppThemeProvider(
        data: themeData,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          locale: const Locale('en'),
          theme: themeData.themeData,
          home: BlocProvider<SettingsBloc>.value(
            value: settings,
            child: SeaBattleResultScreen(args: args),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// The headline, drawn twice by [TextWithBorder]: outline and fill.
  Finder headline(String text) => find.byWidgetPredicate(
    (widget) => widget is TextWithBorder && widget.text == text,
  );

  /// The board on screen; the other one slides in beside it.
  BattleBoard shownBoard(WidgetTester tester) =>
      tester.widget<BattleBoard>(find.byType(BattleBoard).hitTestable());

  /// How visible the opponent's [ship] is, from 0 to 1.
  double opacityOf(WidgetTester tester, ShipEntity ship) {
    final opponentBoard = find.byWidgetPredicate(
      (widget) => widget is BattleBoard && !widget.isOwnBoard,
    );
    final cellSize = tester.widget<BattleBoard>(opponentBoard).cellSize;
    final view = find.descendant(
      of: opponentBoard,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ShipView &&
            widget.length == ship.length &&
            widget.orientation == ship.orientation,
      ),
    );
    final position = find.ancestor(
      of: view,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Positioned &&
            widget.left == ship.origin.column * cellSize &&
            widget.top == ship.origin.row * cellSize,
      ),
    );
    return tester
        .widget<Opacity>(
          find.descendant(of: position, matching: find.byType(Opacity)).first,
        )
        .opacity;
  }

  group('a defeat', () {
    testWidgets("opens on the opponent's board, and only says so", (
      tester,
    ) async {
      await pumpResult(
        tester,
        SeaBattleResultArgs(
          battle: lostBattle([largest(opponentFleet)]),
          botDifficulty: .hard,
        ),
      );

      expect(headline('Defeat'), findsOneWidget);
      expect(shownBoard(tester).isOwnBoard, isFalse);
      expect(find.textContaining('Bot level'), findsNothing);
    });

    testWidgets('their surviving ships pop up largest first', (tester) async {
      final survivors = [
        largest(opponentFleet),
        opponentFleet.ships.firstWhere((ship) => ship.length == 1),
      ];
      await pumpResult(
        tester,
        SeaBattleResultArgs(battle: lostBattle(survivors)),
      );

      expect(shownBoard(tester).revealsAfloat, isTrue);
      expect(opacityOf(tester, survivors.first), 0);
      expect(opacityOf(tester, survivors.last), 0);

      // The largest is halfway up; the next is yet to start.
      await tester.pump(const Duration(milliseconds: 600));
      expect(opacityOf(tester, survivors.first), greaterThan(0));
      expect(opacityOf(tester, survivors.last), 0);

      await tester.pump(const Duration(seconds: 1));
      expect(opacityOf(tester, survivors.first), 0.5);
      expect(opacityOf(tester, survivors.last), 0.5);
    });

    testWidgets('a tab slides to its board', (tester) async {
      await pumpResult(
        tester,
        SeaBattleResultArgs(battle: lostBattle([largest(opponentFleet)])),
      );

      await tester.tap(find.text('You'));
      await tester.pumpAndSettle();
      expect(shownBoard(tester).isOwnBoard, isTrue);

      await tester.tap(find.text('Enemy'));
      await tester.pumpAndSettle();
      expect(shownBoard(tester).isOwnBoard, isFalse);
    });

    testWidgets('a swipe slides to the other board', (tester) async {
      await pumpResult(
        tester,
        SeaBattleResultArgs(battle: lostBattle([largest(opponentFleet)])),
      );

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();

      expect(shownBoard(tester).isOwnBoard, isTrue);
    });

    testWidgets('the ships pop up only the first time', (tester) async {
      final survivor = largest(opponentFleet);
      await pumpResult(
        tester,
        SeaBattleResultArgs(battle: lostBattle([survivor])),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('You'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enemy'));
      // Sliding back in, already up: a replay would still be waiting.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(opacityOf(tester, survivor), 0.5);
    });

    testWidgets('says when the opponent fleet could not be loaded', (
      tester,
    ) async {
      final battle = lostBattle([largest(opponentFleet)]);
      await pumpResult(
        tester,
        SeaBattleResultArgs(
          battle: SeaBattleEntity(
            playerBoard: battle.playerBoard,
            opponentBoard: battle.opponentBoard.withoutFleet,
            turn: battle.turn,
          ),
        ),
      );

      expect(find.text("Couldn't load their ships"), findsOneWidget);
    });
  });

  group('a victory', () {
    testWidgets("opens on the player's board", (tester) async {
      await pumpResult(
        tester,
        SeaBattleResultArgs(battle: wonBattle(lost: 3)),
      );

      expect(headline('Victory!'), findsOneWidget);
      expect(shownBoard(tester).isOwnBoard, isTrue);
    });

    testWidgets("by the opponent leaving shows only the player's board", (
      tester,
    ) async {
      await pumpResult(
        tester,
        SeaBattleResultArgs(
          battle: SeaBattleEntity(
            playerBoard: shotAt(playerFleet),
            opponentBoard: const SeaBattleBoardEntity(),
            turn: .player,
          ),
          forfeit: true,
        ),
      );

      expect(headline('Victory!'), findsOneWidget);
      expect(find.text('Your opponent left the battle'), findsOneWidget);
      expect(find.text('Enemy'), findsNothing);
      expect(find.byType(BattleBoard), findsOneWidget);
      expect(shownBoard(tester).isOwnBoard, isTrue);
    });
  });
}
