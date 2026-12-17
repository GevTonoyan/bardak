import 'package:bardak/core/app_ui/widgets/app_button/app_button.dart';
import 'package:bardak/core/app_ui/widgets/app_spacings.dart';
import 'package:bardak/core/app_ui/widgets/page_dots.dart';
import 'package:bardak/core/app_ui/widgets/screen_background.dart';
import 'package:bardak/core/app_ui/widgets/text_with_border.dart';
import 'package:bardak/core/extensions/context_extension.dart';
import 'package:bardak/core/generated/assets/assets.gen.dart';
import 'package:bardak/features/analytics/domain/entities/events/onboarding_events.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:bardak/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:bardak/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:bardak/features/onboarding/presentation/ui/widgets/onboarding_illustrations.dart';
import 'package:bardak/features/onboarding/presentation/ui/widgets/onboarding_theme_picker.dart';
import 'package:bardak/features/settings/presentation/ui/app_languages_list.dart';
import 'package:bardak/features/splash/presentation/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// First-launch introduction: language choice, then a few pages about the
/// app. Finishing or skipping it leads home and is remembered.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const routePath = '/onboarding';

  static const _pageCount = 4;
  static const _maxContentWidth = 500.0;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;
  bool _isLeaving = false;

  /// Whether the player skipped before the last page.
  bool _isSkipped = false;

  bool get _isLastPage => _index == OnboardingScreen._pageCount - 1;

  @override
  void initState() {
    super.initState();
    context.read<AnalyticsBloc>().add(
      const LogAnalytics(TutorialBeginEvent()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _complete({required bool isSkipped}) {
    _isSkipped = isSkipped;
    context.read<OnboardingBloc>().add(const CompleteOnboarding());
  }

  void _onButtonPressed() {
    if (_isLastPage) {
      _complete(isSkipped: false);
      return;
    }

    _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return BlocListener<OnboardingBloc, OnboardingState>(
      listenWhen: (previous, current) =>
          !previous.isCompleted && current.isCompleted,
      listener: (context, _) {
        context.read<AnalyticsBloc>().add(
          LogAnalytics(TutorialCompleteEvent(isSkipped: _isSkipped)),
        );
        setState(() => _isLeaving = true);
      },
      // Splash appears without a transition, so the content fades out
      // first and only the shared gradient remains underneath its logo.
      child: GradientBackground(
        child: IgnorePointer(
          ignoring: _isLeaving,
          child: AnimatedOpacity(
            opacity: _isLeaving ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            onEnd: () {
              if (_isLeaving) context.goNamed(SplashScreen.routePath);
            },
            child: SafeArea(
              bottom: false,
              // On tablets the content keeps a phone-like column instead of
              // stretching across the whole screen.
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: OnboardingScreen._maxContentWidth,
                  ),
                  child: Column(
                    children: [
                      height20,
                      Expanded(
                        child: PageView(
                          controller: _controller,
                          onPageChanged: (index) =>
                              setState(() => _index = index),
                          children: [
                            const _WelcomePage(),
                            _InfoPage(
                              illustration: const OnboardingGamesIllustration(),
                              title: l10n.onboarding_gamesTitle,
                              description: l10n.onboarding_gamesDescription,
                            ),
                            _InfoPage(
                              illustration: const OnboardingThemePicker(),
                              title: l10n.onboarding_themesTitle,
                              description: l10n.onboarding_themesDescription,
                            ),
                            _InfoPage(
                              illustration: const OnboardingRulesIllustration(),
                              title: l10n.onboarding_rulesTitle,
                              description: l10n.onboarding_rulesDescription,
                            ),
                          ],
                        ),
                      ),
                      PageDots(
                        count: OnboardingScreen._pageCount,
                        activeIndex: _index,
                      ),
                      height30,
                      Padding(
                        padding: const .symmetric(horizontal: 20),
                        child: AppButton(
                          label: _isLastPage
                              ? l10n.onboarding_start
                              : l10n.onboarding_next,
                          color: colors.green,
                          onPressed: _onButtonPressed,
                        ),
                      ),
                      // Kept in the layout on the last page so the button
                      // stays put.
                      Visibility.maintain(
                        visible: !_isLastPage,
                        child: _SkipLink(
                          onTap: () => _complete(isSkipped: true),
                        ),
                      ),
                      SizedBox(height: 4 + bottomInset),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A quiet text link under the main button, so skipping stays possible
/// without competing with "Next".
class _SkipLink extends StatelessWidget {
  const _SkipLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: .opaque,
      onTap: onTap,
      child: Padding(
        padding: const .symmetric(horizontal: 32, vertical: 14),
        child: Text(
          context.l10n.onboarding_skip,
          style: context.typography.regular18.copyWith(
            color: context.colors.white50,
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  // Roughly the height of everything below the logo: title, description
  // and the three language buttons.
  static const _contentHeight = 380.0;
  static const _maxLogoSize = 150.0;
  static const _minLogoSize = 72.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        // The logo takes the room the rest leaves, and is dropped when too
        // small, so the language buttons always fit. Very large text can
        // still exceed the page, hence the scroll view.
        final logoSize = (constraints.maxHeight - _contentHeight).clamp(
          0.0,
          _maxLogoSize,
        );

        return SingleChildScrollView(
          padding: const .symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: .center,
              children: [
                if (logoSize >= _minLogoSize) ...[
                  Assets.images.logo.image(
                    height: logoSize,
                    width: logoSize,
                    fit: .contain,
                  ),
                  height20,
                ],
                _PageText(
                  title: l10n.onboarding_welcomeTitle,
                  description: l10n.onboarding_welcomeDescription,
                  descriptionLines: 1,
                ),
                height30,
                const AppLanguagesList(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({
    required this.illustration,
    required this.title,
    required this.description,
  });

  final Widget illustration;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: FittedBox(fit: .scaleDown, child: illustration),
            ),
          ),
          height30,
          _PageText(title: title, description: description),
          height20,
        ],
      ),
    );
  }
}

/// A page's title and description, each in a slot sized for a fixed number
/// of lines, so switching language or page never moves anything around.
class _PageText extends StatelessWidget {
  const _PageText({
    required this.title,
    required this.description,
    this.descriptionLines = 3,
  });

  static const _titleLines = 2;

  final String title;
  final String description;
  final int descriptionLines;

  @override
  Widget build(BuildContext context) {
    final typography = context.typography;
    final descriptionStyle = typography.regular20.copyWith(
      color: context.colors.white50,
    );

    return Column(
      spacing: 12,
      children: [
        _LinesSlot(
          lines: _titleLines,
          style: typography.regular28,
          alignment: .bottomCenter,
          child: TextWithBorder(
            title,
            style: typography.regular28,
            borderWidth: 4,
            textAlign: .center,
          ),
        ),
        _LinesSlot(
          lines: descriptionLines,
          style: descriptionStyle,
          alignment: .topCenter,
          child: Text(
            description,
            textAlign: .center,
            style: descriptionStyle,
          ),
        ),
      ],
    );
  }
}

/// Reserves the height of [lines] lines of [style] (measured by an invisible
/// placeholder, so it follows the font and text scale) and places [child]
/// inside it.
class _LinesSlot extends StatelessWidget {
  const _LinesSlot({
    required this.lines,
    required this.style,
    required this.alignment,
    required this.child,
  });

  final int lines;
  final TextStyle style;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: alignment,
      children: [
        ExcludeSemantics(
          child: Visibility.maintain(
            visible: false,
            child: Text('\n' * (lines - 1), style: style),
          ),
        ),
        child,
      ],
    );
  }
}
