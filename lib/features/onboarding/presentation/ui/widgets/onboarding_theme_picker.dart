import 'package:bardak/core/app_ui/theme/colors/app_color_scheme.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/features/analytics/domain/entities/events/app_events.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_event.dart';
import 'package:bardak/features/settings/presentation/bloc/settings_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every color scheme as a swatch; tapping one applies it right away.
class OnboardingThemePicker extends StatelessWidget {
  const OnboardingThemePicker({super.key});

  static const _perRow = 5;

  @override
  Widget build(BuildContext context) {
    const schemes = AppColorScheme.values;

    return BlocSelector<SettingsBloc, SettingsState, AppColorScheme>(
      selector: (state) => state.appSettings.colorScheme,
      builder: (context, selected) => Column(
        mainAxisSize: .min,
        spacing: 16,
        children: [
          for (var start = 0; start < schemes.length; start += _perRow)
            Row(
              mainAxisSize: .min,
              spacing: 16,
              children: [
                for (final scheme in schemes.skip(start).take(_perRow))
                  _Swatch(
                    scheme: scheme,
                    isSelected: scheme == selected,
                    onTap: () {
                      if (scheme != selected) {
                        context.read<AnalyticsBloc>().add(
                          LogAnalytics(
                            ThemeChangedEvent(
                              theme: scheme.name,
                              picker: .onboarding,
                            ),
                          ),
                        );
                      }
                      context.read<SettingsBloc>().add(
                        ChangeColorScheme(colorScheme: scheme),
                      );
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.scheme,
    required this.isSelected,
    required this.onTap,
  });

  final AppColorScheme scheme;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final schemeColors = scheme.colors;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.15 : 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: .circle,
            gradient: LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              colors: [schemeColors.firstGradient, schemeColors.secondGradient],
            ),
            border: Border.all(
              color: isSelected ? colors.white : colors.white50,
              width: isSelected ? 4 : 2,
            ),
            boxShadow: [
              BoxShadow(offset: const Offset(0, 4), color: colors.shadow),
            ],
          ),
          child: isSelected
              ? Icon(Icons.check_rounded, size: 28, color: colors.white)
              : null,
        ),
      ),
    );
  }
}
