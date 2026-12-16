import 'package:bardak/core/app_ui/widgets/app_button/app_button.dart';
import 'package:bardak/core/app_ui/widgets/rules_carousel.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/features/games/alias/alias_rules/presentation/ui/widgets/alias_rule_illustrations.dart';
import 'package:bardak/features/games/alias/alias_settings/domain/entities/alias_mode.dart';
import 'package:flutter/material.dart';

/// A full-screen, swipeable "how to play" tutorial for Alias. A mode toggle
/// swaps the mode-specific steps; the general rules follow either way.
class AliasRulesScreen extends StatefulWidget {
  const AliasRulesScreen({super.key});

  static const routePath = 'aliasRules';

  @override
  State<AliasRulesScreen> createState() => _AliasRulesScreenState();
}

class _AliasRulesScreenState extends State<AliasRulesScreen> {
  AliasMode _mode = AliasMode.card;

  List<RuleStep> _steps(BuildContext context) {
    final l10n = context.l10n;

    final modeSteps = switch (_mode) {
      AliasMode.card => [
        RuleStep(
          illustration: const AliasCardIllustration(),
          title: l10n.alias_rule_card_1_title,
          description: l10n.alias_rule_card_1,
        ),
        RuleStep(
          illustration: const AliasClearCardIllustration(),
          title: l10n.alias_rule_card_2_title,
          description: l10n.alias_rule_card_2,
        ),
      ],
      AliasMode.singleWord => [
        RuleStep(
          illustration: const AliasFocusWordIllustration(),
          title: l10n.alias_rule_one_word_1_title,
          description: l10n.alias_rule_one_word_1,
        ),
        RuleStep(
          illustration: const AliasSkipIllustration(),
          title: l10n.alias_rule_one_word_2_title,
          description: l10n.alias_rule_one_word_2,
        ),
      ],
    };

    return [
      ...modeSteps,
      RuleStep(
        illustration: const AliasPointsIllustration(),
        title: l10n.alias_rule_general_1_title,
        description: l10n.alias_rule_general_1,
      ),
      RuleStep(
        illustration: const AliasExplainIllustration(),
        title: l10n.alias_rule_general_2_title,
        description: l10n.alias_rule_general_2,
      ),
      RuleStep(
        illustration: const AliasNoCheatingIllustration(),
        title: l10n.alias_rule_general_3_title,
        description: l10n.alias_rule_general_3,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // A fresh key per mode resets the carousel to the first page on toggle.
    return RulesCarousel(
      key: ValueKey(_mode),
      header: _ModeToggle(
        mode: _mode,
        onChanged: (mode) => setState(() => _mode = mode),
      ),
      steps: _steps(context),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final AliasMode mode;
  final ValueChanged<AliasMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: AppButton(
            label: l10n.alias_mode_classic,
            color: colors.white20,
            size: .medium,
            isPressed: mode == AliasMode.card,
            pressedColor: colors.white,
            pressedTextColor: colors.secondary,
            onPressed: () => onChanged(AliasMode.card),
          ),
        ),
        Expanded(
          child: AppButton(
            label: l10n.alias_mode_one_word,
            color: colors.white20,
            size: .medium,
            isPressed: mode == AliasMode.singleWord,
            pressedColor: colors.white,
            pressedTextColor: colors.secondary,
            onPressed: () => onChanged(AliasMode.singleWord),
          ),
        ),
      ],
    );
  }
}
