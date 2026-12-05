import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../extensions/context_extension.dart';

class StudioTopics extends StatefulWidget {
  const StudioTopics(
      {super.key,
      required this.titleKey,
      required this.prefix,
      required this.topics});
  final String titleKey, prefix;
  final List<(String, IconData)> topics;
  @override
  State<StudioTopics> createState() => _StudioTopicsState();
}

class _StudioTopicsState extends State<StudioTopics> {
  late String active = widget.topics.first.$1;
  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
          header: true,
          child: Text(context.tr(widget.titleKey),
              style: context.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800))),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final (id, icon) in widget.topics)
          ChoiceChip(
              showCheckmark: false,
              backgroundColor: colors.bgCard,
              selectedColor: const Color(0xfff5d78a),
              labelStyle: context.textTheme.labelLarge?.copyWith(
                  color:
                      id == active ? const Color(0xff342709) : colors.textMain),
              avatar: Icon(icon,
                  size: 18,
                  color: id == active
                      ? const Color(0xff342709)
                      : colors.textMuted),
              selected: id == active,
              label: Text(context.tr('${widget.prefix}.$id.title')),
              onSelected: (_) => setState(() => active = id)),
      ]),
      const SizedBox(height: 8),
      Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: colors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.borderSubtle)),
          child: TweenAnimationBuilder<double>(
              key: ValueKey(active),
              tween: Tween(begin: 0, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              builder: (_, value, child) => Transform.translate(
                  offset: Offset(0, 5 * (1 - value)),
                  child: Opacity(opacity: value, child: child)),
              child: Semantics(
                  liveRegion: true,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('${widget.prefix}.$active.heading'),
                            style: context.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(context.tr('${widget.prefix}.$active.body'),
                            style: context.textTheme.bodyMedium?.copyWith(
                                height: 1.55, color: colors.textMuted)),
                      ])))),
    ]);
  }
}
