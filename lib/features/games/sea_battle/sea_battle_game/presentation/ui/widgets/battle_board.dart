import 'dart:math';

import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/board_coordinate.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_board_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/sea_battle_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/domain/entities/ship_entity.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/widgets/cell_mark.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/widgets/sea_battle_grid.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/widgets/ship_view.dart';
import 'package:bardak/features/games/sea_battle/sea_battle_game/presentation/ui/widgets/shot_effect.dart';
import 'package:flutter/material.dart';

/// One side's board during the battle, with every shot marked on it.
///
/// Draws the fleet when it is known — always on the player's own board,
/// and on the opponent's once it is revealed after the battle — and only
/// the ships already sunk otherwise. The latest shot plays its
/// [ShotEffect], and sinking a ship shakes the board.
class BattleBoard extends StatefulWidget {
  const BattleBoard({
    required this.board,
    required this.cellSize,
    required this.isOwnBoard,
    this.lastShot,
    this.onCellTap,
    this.revealsAfloat = false,
    super.key,
  });

  final SeaBattleBoardEntity board;
  final double cellSize;

  /// Whether this is the player's board. On the opponent's, revealed ships
  /// that were never sunk are drawn faded.
  final bool isOwnBoard;

  /// The most recent shot on this board: outlined and animated.
  final ShotEntity? lastShot;

  /// Called with the tapped cell; null leaves the board read-only.
  final ValueChanged<BoardCoordinate>? onCellTap;

  /// Whether the revealed ships nobody sank pop up one by one, largest
  /// first, rather than being there from the start.
  final bool revealsAfloat;

  @override
  State<BattleBoard> createState() => _BattleBoardState();
}

class _BattleBoardState extends State<BattleBoard>
    with TickerProviderStateMixin {
  /// Pause before the first ship nobody sank pops up.
  static const _revealDelay = Duration(milliseconds: 400);

  /// Time between one ship popping up and the next.
  static const _revealStep = Duration(milliseconds: 250);

  /// Time each ship takes to pop up.
  static const _revealPop = Duration(milliseconds: 400);

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  /// Ships nobody sank, in the order they pop up.
  late final List<ShipEntity> _afloat = [
    ...widget.board.afloatShips,
  ]..sort((a, b) => b.length.compareTo(a.length));

  /// Runs once through every pop-up; already done when nothing pops up.
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration:
        _revealDelay + _revealStep * max(0, _afloat.length - 1) + _revealPop,
    value: widget.revealsAfloat ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.revealsAfloat) _reveal.forward();
  }

  @override
  void didUpdateWidget(BattleBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shot = widget.lastShot;
    if (shot != oldWidget.lastShot && shot?.result == .sunk) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cellSize = widget.cellSize;
    final board = widget.board;
    final sunkShips = board.sunkShips;
    final ships = board.fleet?.ships ?? sunkShips;
    final revealMicros = _reveal.duration!.inMicroseconds;
    final lastShot = widget.lastShot;
    final onCellTap = widget.onCellTap;
    // Water marked around a sunk ship was never fired at.
    final aroundSunk = {for (final ship in sunkShips) ...ship.surroundingCells};

    return AnimatedBuilder(
      animation: _shake,
      // A quick side-to-side shake that dies down.
      builder: (context, child) => Transform.translate(
        offset: Offset(
          sin(_shake.value * pi * 6) * (1 - _shake.value) * cellSize * 0.2,
          0,
        ),
        child: child,
      ),
      child: GestureDetector(
        onTapUp: onCellTap == null
            ? null
            : (details) => onCellTap(
                BoardCoordinate(
                  details.localPosition.dy ~/ cellSize,
                  details.localPosition.dx ~/ cellSize,
                ),
              ),
        child: Stack(
          clipBehavior: .none,
          children: [
            SeaBattleGrid(cellSize: cellSize),
            for (final ship in ships)
              Positioned(
                left: ship.origin.column * cellSize,
                top: ship.origin.row * cellSize,
                child: _ShipPopUp(
                  reveal: _reveal,
                  // Where in the reveal this ship pops up, if it does.
                  interval: switch (_afloat.indexOf(ship)) {
                    -1 => null,
                    final index => Interval(
                      (_revealDelay + _revealStep * index).inMicroseconds /
                          revealMicros,
                      (_revealDelay + _revealStep * index + _revealPop)
                              .inMicroseconds /
                          revealMicros,
                    ),
                  },
                  // Ships nobody found are shown faded once the fleet is
                  // revealed.
                  opacity: widget.isOwnBoard || sunkShips.contains(ship)
                      ? 1
                      : 0.5,
                  child: ShipView(
                    length: ship.length,
                    cellSize: cellSize,
                    orientation: ship.orientation,
                  ),
                ),
              ),
            for (final cell in board.missCells)
              _Mark(
                // Keeps each mark's own entrance when new ones are added.
                key: ValueKey(cell),
                cell: cell,
                cellSize: cellSize,
                type: aroundSunk.contains(cell) ? .cleared : .miss,
                // Only the shot just fired dives in.
                animateIn: cell == lastShot?.cell,
              ),
            for (final cell in board.hitCells)
              _Mark(cell: cell, cellSize: cellSize, type: .hit),
            if (lastShot != null) ...[
              // A sunk ship turns all red; the frame would only break it up.
              if (lastShot.result != .sunk)
                _LastShotFrame(cell: lastShot.cell, cellSize: cellSize),
              Positioned(
                left: (lastShot.cell.column - 1) * cellSize,
                top: (lastShot.cell.row - 1) * cellSize,
                child: ShotEffect(
                  key: ValueKey(lastShot),
                  result: lastShot.result,
                  cellSize: cellSize,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A ship growing into place, with a little overshoot, over [interval]
/// of [reveal]; just there when [interval] is null.
class _ShipPopUp extends StatelessWidget {
  const _ShipPopUp({
    required this.reveal,
    required this.interval,
    required this.opacity,
    required this.child,
  });

  final Animation<double> reveal;
  final Interval? interval;

  /// The ship's opacity once it is up.
  final double opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final interval = this.interval;
    if (interval == null) return Opacity(opacity: opacity, child: child);

    return AnimatedBuilder(
      animation: reveal,
      builder: (context, child) {
        final progress = interval.transform(reveal.value);
        return Opacity(
          opacity: opacity * progress,
          child: Transform.scale(
            scale: 0.4 + 0.6 * Curves.easeOutBack.transform(progress),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({
    required this.cell,
    required this.cellSize,
    required this.type,
    this.animateIn = false,
    super.key,
  });

  final BoardCoordinate cell;
  final double cellSize;
  final CellMarkType type;
  final bool animateIn;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: cell.column * cellSize,
      top: cell.row * cellSize,
      child: IgnorePointer(
        child: CellMark(
          type: type,
          cellSize: cellSize,
          animateIn: animateIn,
        ),
      ),
    );
  }
}

/// An orange outline around the latest shot.
class _LastShotFrame extends StatelessWidget {
  const _LastShotFrame({required this.cell, required this.cellSize});

  final BoardCoordinate cell;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: cell.column * cellSize,
      top: cell.row * cellSize,
      child: IgnorePointer(
        child: Container(
          width: cellSize,
          height: cellSize,
          decoration: BoxDecoration(
            border: .all(color: context.colors.orange, width: 2),
          ),
        ),
      ),
    );
  }
}
