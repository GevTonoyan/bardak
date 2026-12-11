import 'package:bardak/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';

/// The four games as colored tiles, in their home-screen colors.
class OnboardingGamesIllustration extends StatelessWidget {
  const OnboardingGamesIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: .min,
      spacing: 16,
      children: [
        Row(
          mainAxisSize: .min,
          spacing: 16,
          children: [
            _GameTile(
              color: colors.green,
              icon: Icons.chat_bubble_rounded,
              label: l10n.alias,
            ),
            _GameTile(
              color: colors.purple,
              icon: Icons.visibility_off_rounded,
              label: l10n.spyMode,
            ),
          ],
        ),
        Row(
          mainAxisSize: .min,
          spacing: 16,
          children: [
            _GameTile(
              color: colors.orange,
              icon: Icons.grid_on_rounded,
              label: l10n.sudoku,
            ),
            _GameTile(
              color: colors.blue,
              icon: Icons.sailing_rounded,
              label: l10n.seaBattle,
            ),
          ],
        ),
      ],
    );
  }
}

/// A big rules book badge, hinting that rules are always one tap away.
class OnboardingRulesIllustration extends StatelessWidget {
  const OnboardingRulesIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        color: colors.secondary,
        shape: .circle,
        border: Border.all(color: colors.white, width: 5),
        boxShadow: [
          BoxShadow(offset: const Offset(0, 6), color: colors.shadow),
        ],
      ),
      child: Icon(Icons.menu_book_rounded, size: 76, color: colors.white),
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({
    required this.color,
    required this.icon,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: 140,
      height: 120,
      padding: const .all(8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: .circular(20),
        border: Border.all(color: colors.white, width: 3),
        boxShadow: [
          BoxShadow(offset: const Offset(0, 5), color: colors.shadow),
        ],
      ),
      child: Column(
        mainAxisAlignment: .center,
        spacing: 8,
        children: [
          Icon(icon, size: 40, color: colors.white),
          FittedBox(
            fit: .scaleDown,
            child: Text(label, style: context.typography.regular18),
          ),
        ],
      ),
    );
  }
}
