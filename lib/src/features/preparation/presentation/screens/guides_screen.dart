import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../extensions/context_extension.dart';
import '../../../../routing/app_routes.dart';
import '../../../../shared/app_assets.dart';
import '../../../../shared/widgets/etbaly_image_viewer.dart';
import '../widgets/preparation_page.dart';

class GuidesScreen extends StatelessWidget {
  const GuidesScreen({super.key});

  static const _topics = [
    ('brief', Icons.edit_note_rounded),
    ('storyboard', Icons.movie_creation_outlined),
    ('handoff', Icons.layers_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: colors.borderSubtle),
    );
    return PreparationPage(
      title: context.tr('guides.title'),
      intro: context.tr('guides.intro'),
      children: [
        const _PosterComparison(),
        const SizedBox(height: 16),
        for (final (id, icon) in _topics)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              key: PageStorageKey(id),
              shape: shape,
              collapsedShape: shape,
              clipBehavior: Clip.antiAlias,
              backgroundColor: colors.bgCard,
              collapsedBackgroundColor: colors.bgCard,
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: Icon(icon, color: colors.primary),
              title: Text(context.tr('guides.$id.title')),
              subtitle: Text(context.tr('guides.$id.summary')),
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Divider(color: colors.borderSubtle),
                Text(context.tr('guides.$id.method')),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.bgSubtle,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('guides.example'),
                            style: context.textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(context.tr('guides.$id.example')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.widgets_outlined),
            label: Text(context.tr('agencyServices.title')),
            onPressed: () => context.go(AppRoutes.services),
          ),
        ),
      ],
    );
  }
}

class _PosterComparison extends StatefulWidget {
  const _PosterComparison();

  @override
  State<_PosterComparison> createState() => _PosterComparisonState();
}

class _PosterComparisonState extends State<_PosterComparison> {
  bool? _darkPoster;

  @override
  Widget build(BuildContext context) {
    final images = [
      for (final dark in [false, true])
        EtbalyViewerImage(
          provider: AssetImage(AppAssets.careersIntro(
              isArabic: context.locale.languageCode == 'ar', isDark: dark)),
          title: context.tr(dark ? 'guides.dark' : 'guides.light'),
        ),
    ];
    final darkPoster = _darkPoster ?? context.isDarkMode;
    final index = darkPoster ? 1 : 0;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: context.etbalyColors.bgCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
              onTap: () => showEtbalyImageViewer(context,
                  images: images, initialIndex: index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 1917 / 821,
                    child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        layoutBuilder: (current, previous) => Stack(
                                fit: StackFit.expand,
                                children: [
                                  ...previous,
                                  if (current != null) current
                                ]),
                        child: Image(
                            key: ValueKey(images[index].provider),
                            image: images[index].provider,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true)),
                  ),
                  ListTile(
                    title: Text(context.tr('guides.compare')),
                    subtitle: Text(context.tr('guides.compareHint')),
                    trailing: const Icon(Icons.zoom_out_map_rounded),
                  ),
                ],
              )),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.light_mode_outlined),
                    label: Text(context.tr('guides.lightBackground'))),
                ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.dark_mode_outlined),
                    label: Text(context.tr('guides.darkBackground'))),
              ],
              selected: {darkPoster},
              onSelectionChanged: (values) =>
                  setState(() => _darkPoster = values.single),
            ),
          ),
        ],
      ),
    );
  }
}
