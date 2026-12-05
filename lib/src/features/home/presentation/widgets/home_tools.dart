part of '../screens/home_page.dart';

class _HomeTools extends StatelessWidget {
  const _HomeTools();

  @override
  Widget build(BuildContext context) {
    return _ToolCard(
        title: context.tr('guides.title'),
        subtitle: context.tr('home.guideHint'),
        icon: Icons.auto_stories_outlined,
        accent: const Color(0xffaa8df6),
        onTap: () => context.go(AppRoutes.guides));
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.accent,
      required this.onTap});
  final String title, subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    return Material(
      color: colors.bgCard,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.borderSubtle)),
      child: InkWell(
          onTap: onTap,
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                DecoratedBox(
                    decoration: BoxDecoration(
                        color: accent.withValues(alpha: .22),
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Icon(icon,
                            size: 24,
                            color: context.isDarkMode
                                ? accent
                                : Color.alphaBlend(Colors.black38, accent)))),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: context.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(subtitle,
                          style: context.textTheme.bodySmall
                              ?.copyWith(height: 1.5, color: colors.textMuted)),
                    ])),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded,
                    size: 18, color: colors.textMuted),
              ]))),
    );
  }
}
