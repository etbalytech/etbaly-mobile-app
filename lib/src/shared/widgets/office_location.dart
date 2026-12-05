import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../extensions/context_extension.dart';
import '../../services/copy_service.dart';
import '../../services/url_launcher_service.dart';

class OfficeLocationButton extends StatelessWidget {
  const OfficeLocationButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    return IconButton(
      tooltip: context.tr('office.title'),
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      style: IconButton.styleFrom(
          foregroundColor:
              context.isDarkMode ? colors.goldLight : colors.primaryDark),
      icon: const Icon(Icons.location_on_outlined, size: 25),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 520),
        showDragHandle: true,
        backgroundColor: colors.bgCard,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : null,
        builder: (_) => const _OfficeSheet(),
      ),
    );
  }
}

class _OfficeSheet extends StatefulWidget {
  const _OfficeSheet();

  @override
  State<_OfficeSheet> createState() => _OfficeSheetState();
}

class _OfficeSheetState extends State<_OfficeSheet> {
  // Same office pin as the contact page on Etba3ly’s website.
  static const _googleMaps = 'https://maps.app.goo.gl/kHdWiv47KVqSdRgd8';
  static const _appleMaps =
      'https://maps.apple.com/place?coordinate=31.0947248,29.7536868&name=Etba3ly';
  String? _feedback;

  Future<void> _open(bool apple) async {
    final result = await UrlLauncherService.instance
        .launch(apple ? _appleMaps : _googleMaps);
    if (mounted) {
      setState(() => _feedback = result.isLeft() ? 'office.openError' : null);
    }
  }

  Future<void> _copy(String address) async {
    final result = await CopyService.instance.copy(address);
    if (mounted) {
      setState(() =>
          _feedback = result.isRight() ? 'office.copied' : 'office.copyError');
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.textTheme;
    final colors = context.etbalyColors;
    final platform = Theme.of(context).platform;
    final apple =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    final address = context.tr('office.address');
    final landmark = context.tr('office.landmark');
    final copied = _feedback == 'office.copied';
    return SingleChildScrollView(
        child: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(22, 0, 22, 20),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    DecoratedBox(
                        decoration: BoxDecoration(
                            color: colors.bgSubtle,
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Icon(Icons.location_on_rounded,
                                size: 28,
                                color: context.isDarkMode
                                    ? colors.goldLight
                                    : colors.primaryDark))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Semantics(
                            header: true,
                            child: Text(context.tr('office.title'),
                                style: type.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.textMain)))),
                  ]),
                  const SizedBox(height: 18),
                  Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: colors.bgMain,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.borderSubtle)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SelectableText(address,
                                style: type.titleMedium?.copyWith(
                                    color: colors.textMain,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(landmark,
                                style: type.bodyMedium?.copyWith(
                                    color: colors.textMuted, height: 1.5)),
                            const SizedBox(height: 6),
                            TextButton.icon(
                                style: TextButton.styleFrom(
                                    foregroundColor: context.isDarkMode
                                        ? colors.goldLight
                                        : colors.primaryDark),
                                onPressed: () => _copy('$address\n$landmark'),
                                icon: Icon(
                                    copied
                                        ? Icons.check_rounded
                                        : Icons.copy_rounded,
                                    size: 16),
                                label: Semantics(
                                    liveRegion: true,
                                    child: Text(context.tr(copied
                                        ? 'office.copied'
                                        : 'office.copy')))),
                          ])),
                  if (_feedback != null && !copied)
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Semantics(
                            liveRegion: true,
                            child: Text(context.tr(_feedback!),
                                style: type.bodyMedium
                                    ?.copyWith(color: context.colors.error)))),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xfff5d78a),
                        foregroundColor: const Color(0xff33250c),
                        minimumSize: const Size(48, 52),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15))),
                    onPressed: () => _open(apple),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(
                        context.tr(apple ? 'office.apple' : 'office.google')),
                  ),
                ])));
  }
}
