import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../extensions/context_extension.dart';
import '../../../../shared/app_assets.dart';
import '../../../../shared/widgets/studio_cover.dart';
import '../../data/agency_service.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key, this.initialService});
  final String? initialService;
  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  late AgencyService _selected = AgencyService.values.firstWhere(
      (service) => service.name == widget.initialService,
      orElse: () => AgencyService.design);

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final prefix = 'agencyServices.${_selected.name}';
    final termBorder = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.borderSubtle));
    return Material(
        color: colors.bgMain,
        child: SafeArea(
            top: false,
            child: Center(
                child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    if (context.canPop())
                      Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: BackButton(onPressed: () => context.pop())),
                    StudioCover(
                      image: AppAssets.studioDesign,
                      photoAspectRatio: 3.3,
                      title: context.tr('agencyServices.title'),
                      description: context.tr('agencyServices.intro'),
                    ),
                    const SizedBox(height: 16),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      for (final service in AgencyService.values)
                        ChoiceChip(
                            selected: service == _selected,
                            showCheckmark: false,
                            backgroundColor: colors.bgCard,
                            selectedColor: const Color(0xfff5d78a),
                            labelStyle: context.textTheme.labelLarge?.copyWith(
                                color: service == _selected
                                    ? const Color(0xff342709)
                                    : colors.textMain),
                            avatar: Icon(service.icon,
                                size: 19,
                                color: service == _selected
                                    ? const Color(0xff342709)
                                    : colors.textMuted),
                            label: Text(context
                                .tr('agencyServices.${service.name}.title')),
                            onSelected: (_) =>
                                setState(() => _selected = service)),
                    ]),
                    const SizedBox(height: 18),
                    AnimatedSize(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        alignment: AlignmentDirectional.topStart,
                        curve: Curves.easeOutCubic,
                        child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                                color: colors.bgCard,
                                border: Border.all(color: colors.borderSubtle),
                                borderRadius: BorderRadius.circular(20)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: _selected.accent
                                            .withValues(alpha: .18),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Icon(_selected.icon,
                                            color: context.isDarkMode
                                                ? _selected.accent
                                                : Color.alphaBlend(
                                                    Colors.black54,
                                                    _selected.accent)),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Semantics(
                                            header: true,
                                            liveRegion: true,
                                            child: Text(
                                                context.tr('$prefix.title'),
                                                style: context
                                                    .textTheme.headlineSmall
                                                    ?.copyWith(
                                                        color: colors.textMain,
                                                        fontWeight:
                                                            FontWeight.bold)))),
                                  ]),
                                  const SizedBox(height: 12),
                                  Text(context.tr('$prefix.body'),
                                      style: context.textTheme.bodyMedium
                                          ?.copyWith(
                                              color: colors.textMuted,
                                              height: 1.55)),
                                  const SizedBox(height: 14),
                                  Divider(
                                      height: 1, color: colors.borderSubtle),
                                  const SizedBox(height: 14),
                                  Row(children: [
                                    Icon(Icons.fact_check_outlined,
                                        size: 19, color: colors.primary),
                                    const SizedBox(width: 8),
                                    Expanded(
                                        child: Text(
                                            context.tr('agencyServices.review'),
                                            style:
                                                context.textTheme.titleSmall)),
                                  ]),
                                  const SizedBox(height: 4),
                                  Text(context.tr('$prefix.check'),
                                      style: context.textTheme.bodyMedium
                                          ?.copyWith(height: 1.5)),
                                ]))),
                    const SizedBox(height: 20),
                    Text(context.tr('agencyServices.examples'),
                        style: context.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(context.tr('$prefix.examples'),
                        style: context.textTheme.bodyMedium
                            ?.copyWith(height: 1.55)),
                    const SizedBox(height: 18),
                    Divider(color: colors.borderSubtle),
                    const SizedBox(height: 8),
                    Text(context.tr('agencyServices.scenario'),
                        style: context.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(context.tr('$prefix.sample'),
                        style: context.textTheme.bodyMedium
                            ?.copyWith(height: 1.55)),
                    const SizedBox(height: 24),
                    Semantics(
                        header: true,
                        child: Text(context.tr('glossary.title'),
                            style: context.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold))),
                    for (final term in _selected.terms)
                      Padding(
                        key: ValueKey(term),
                        padding: const EdgeInsets.only(top: 8),
                        child: ExpansionTile(
                          shape: termBorder,
                          collapsedShape: termBorder,
                          backgroundColor: colors.bgCard,
                          collapsedBackgroundColor: colors.bgCard,
                          textColor: colors.textMain,
                          collapsedTextColor: colors.textMain,
                          expansionAnimationStyle:
                              MediaQuery.disableAnimationsOf(context)
                                  ? AnimationStyle.noAnimation
                                  : null,
                          title: Text(context.tr('glossary.$term.label')),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          expandedCrossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            Text(context.tr('glossary.$term.note'),
                                style: context.textTheme.bodyMedium?.copyWith(
                                    color: colors.textMuted, height: 1.55))
                          ],
                        ),
                      ),
                  ]),
            ))));
  }
}
