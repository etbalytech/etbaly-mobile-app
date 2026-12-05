part of '../screens/home_page.dart';

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton(
      {required this.label,
      required this.onTap,
      this.arrowMotion,
      this.outlined = false});
  final String label;
  final VoidCallback onTap;
  final Animation<double>? arrowMotion;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
              foregroundColor: context.etbalyColors.textMain,
              side: BorderSide(color: context.etbalyColors.borderColor)),
          child: Text(label));
    }
    const arrow = Icon(Icons.arrow_forward_rounded, size: 17);
    final motion = arrowMotion;
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return FilledButton.icon(
        onPressed: onTap,
        style: FilledButton.styleFrom(
            backgroundColor: const Color(0xfff5d78a),
            foregroundColor: const Color(0xff281e1d)),
        label: Text(label),
        icon: motion == null
            ? arrow
            : AnimatedBuilder(
                animation: motion,
                child: arrow,
                builder: (_, child) {
                  final t = const Interval(.58, 1).transform(motion.value);
                  return Transform.translate(
                      key: const ValueKey('hero-cta-arrow'),
                      offset: Offset(direction * 7 * math.sin(math.pi * t), 0),
                      child: child);
                }),
        iconAlignment: IconAlignment.end);
  }
}
