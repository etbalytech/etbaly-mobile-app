part of '../screens/home_page.dart';

class _AgencyServices extends StatelessWidget {
  const _AgencyServices();

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
          header: true,
          child: Text(context.tr('agencyServices.title'),
              style: context.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800))),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, box) {
        final columns = box.maxWidth >= 720 ? 4 : 2;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final service in AgencyService.values)
            SizedBox(
                width: (box.maxWidth - 10 * (columns - 1)) / columns,
                child: Material(
                    color: colors.bgCard,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(color: colors.borderSubtle)),
                    child: InkWell(
                        onTap: () => context.push(Uri(
                                path: AppRoutes.services,
                                queryParameters: {'service': service.name})
                            .toString()),
                        child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Icon(service.icon,
                                        color: context.isDarkMode
                                            ? service.accent
                                            : Color.alphaBlend(Colors.black38,
                                                service.accent)),
                                    const Spacer(),
                                    Icon(Icons.arrow_forward_rounded,
                                        size: 15, color: colors.textMuted),
                                  ]),
                                  const SizedBox(height: 12),
                                  Text(
                                      context.tr(
                                          'agencyServices.${service.name}.title'),
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.w700)),
                                ]))))),
        ]);
      }),
    ]);
  }
}
