import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../extensions/context_extension.dart';

/// A photographic cover with a separate reading surface for both languages.
class StudioCover extends StatelessWidget {
  const StudioCover(
      {super.key,
      required this.image,
      required this.title,
      required this.description,
      this.actions = const [],
      this.photoAspectRatio = 2.32,
      this.titleEffect,
      this.imageOverlay});

  final String image, title, description;
  final List<Widget> actions;
  final double photoAspectRatio;
  final Widget? imageOverlay;
  final Widget Function(Widget)? titleEffect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colors = context.etbalyColors;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    Widget reveal(Widget child, {int delayMs = 0}) {
      if (reducedMotion) return child;
      const duration = Duration(milliseconds: 360);
      return child
          .animate(delay: Duration(milliseconds: delayMs))
          .fadeIn(begin: .3, duration: duration, curve: Curves.easeOut)
          .moveY(
              begin: 9, end: 0, duration: duration, curve: Curves.easeOutCubic);
    }

    final photo = Stack(fit: StackFit.expand, children: [
      Image.asset(image, fit: BoxFit.cover, excludeFromSemantics: true,
          frameBuilder: (context, child, frame, synchronous) {
        if (synchronous || reducedMotion) return child;
        return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: child);
      }),
      if (imageOverlay != null) Positioned.fill(child: imageOverlay!),
    ]);
    final titleText = Text(title,
        style: theme.headlineMedium?.copyWith(
            fontSize: 29,
            height: 1.25,
            fontWeight: FontWeight.w800,
            color: colors.textMain));
    final copy = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          reveal(Semantics(
              header: true, child: titleEffect?.call(titleText) ?? titleText)),
          const SizedBox(height: 8),
          reveal(
              Text(description,
                  style: theme.bodyMedium?.copyWith(
                      fontSize: 15, height: 1.5, color: colors.textMuted)),
              delayMs: 70),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 16),
            reveal(
                Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: actions),
                delayMs: 140),
          ],
        ],
      ),
    );
    return Material(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: colors.borderSubtle)),
      child: ColoredBox(
        color: colors.bgCard,
        child: LayoutBuilder(builder: (context, box) {
          if (box.maxWidth >= 620) {
            return Row(children: [
              Expanded(child: copy),
              Expanded(child: AspectRatio(aspectRatio: 1.30, child: photo)),
            ]);
          }
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(aspectRatio: photoAspectRatio, child: photo),
                copy,
              ]);
        }),
      ),
    );
  }
}
