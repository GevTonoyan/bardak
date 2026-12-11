import 'package:bardak/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';

/// Row of dots tracking pager progress; the active one stretches wider and
/// brighter.
class PageDots extends StatelessWidget {
  const PageDots({required this.count, required this.activeIndex, super.key});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisAlignment: .center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: const .symmetric(horizontal: 4),
            height: 8,
            width: i == activeIndex ? 24 : 8,
            decoration: BoxDecoration(
              color: i == activeIndex ? colors.white : colors.white30,
              borderRadius: .circular(4),
            ),
          ),
      ],
    );
  }
}
