import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;

import '../../extensions/context_extension.dart';
import '../../services/copy_service.dart';
import '../../services/url_launcher_service.dart';
import '../app_assets.dart';

class WhatsAppContact extends StatefulWidget {
  const WhatsAppContact({super.key});
  @override
  State<WhatsAppContact> createState() => _WhatsAppContactState();
}

class _WhatsAppContactState extends State<WhatsAppContact>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  bool? _reduced;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced == _reduced) return;
    _reduced = reduced;
    if (reduced) {
      _pulse.value = 1;
    } else {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xff25d366);
    return IconButton(
      tooltip: context.tr('contact.title'),
      constraints: const BoxConstraints.tightFor(width: 46, height: 46),
      padding: EdgeInsets.zero,
      icon: AnimatedBuilder(
        animation: _pulse,
        child: Image.asset(AppAssets.whatsapp,
            width: 28, height: 28, cacheWidth: 112, excludeFromSemantics: true),
        builder: (context, child) {
          final strength = (_reduced ?? true) || !_pulse.isAnimating
              ? 0.0
              : math.pow(math.sin(2 * math.pi * _pulse.value), 2).toDouble();
          return SizedBox.square(
              dimension: 40,
              child: Stack(alignment: Alignment.center, children: [
                if (strength > 0)
                  Container(
                      width: 30 + 8 * strength,
                      height: 30 + 8 * strength,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: green.withValues(alpha: .45 * strength)))),
                child!,
              ]));
        },
      ),
      onPressed: () async {
        await showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            useSafeArea: true,
            isScrollControlled: true,
            showDragHandle: true,
            constraints: const BoxConstraints(maxWidth: 520),
            backgroundColor: context.etbalyColors.bgCard,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
                ? AnimationStyle.noAnimation
                : null,
            builder: (_) => const _ContactSheet());
        if (mounted && _reduced == false) _pulse.forward(from: 0);
      },
    );
  }
}

class _ContactSheet extends StatefulWidget {
  const _ContactSheet();
  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  static const _number = '01010285020';
  static final _internationalNumber = '20${_number.substring(1)}';
  static const _android = MethodChannel('com.etba3lydm.app/whatsapp');
  String? _feedback;
  bool _opening = false;

  Future<void> _copy() async {
    final result = await CopyService.instance.copy(_number);
    if (mounted) {
      setState(() => _feedback =
          result.isRight() ? 'contact.copied' : 'contact.copyError');
    }
  }

  // A null result means that the user dismissed the picker.
  Future<bool?> _openInstalled() async {
    if (kIsWeb) return false;
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.android) {
      return await _android.invokeMethod<bool>('openChat', {
            'phone': _internationalNumber,
            'title': context.tr('contact.chooseApp'),
          }) ??
          false;
    }
    if (platform != TargetPlatform.iOS) return false;

    final clients = <String, Uri>{};
    for (final scheme in ['whatsapp-consumer', 'whatsapp-smb']) {
      final uri = Uri(
          scheme: scheme,
          host: 'send',
          queryParameters: {'phone': _internationalNumber});
      if (await launcher.canLaunchUrl(uri)) clients[scheme] = uri;
    }
    if (!mounted) return null;
    if (clients.isEmpty) return false;
    Uri? chosen = clients.values.first;
    if (clients.length > 1) {
      chosen = await showDialog<Uri>(
        context: context,
        builder: (dialog) => SimpleDialog(
          title: Text(dialog.tr('contact.chooseApp')),
          children: [
            for (final client in clients.entries)
              SimpleDialogOption(
                child: Text(dialog.tr(client.key == 'whatsapp-smb'
                    ? 'contact.business'
                    : 'contact.messenger')),
                onPressed: () => Navigator.pop(dialog, client.value),
              ),
          ],
        ),
      );
      if (chosen == null) return null;
    }
    return launcher.launchUrl(chosen,
        mode: launcher.LaunchMode.externalApplication);
  }

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      bool? opened;
      try {
        opened = await _openInstalled();
      } on PlatformException {
        opened = false;
      } on MissingPluginException {
        opened = false;
      }
      if (!mounted || opened == null) return;
      bool success = opened;
      if (!opened) {
        final result = await UrlLauncherService.instance
            .launch('https://wa.me/$_internationalNumber');
        success = result.isRight();
      }
      if (mounted) {
        setState(() => _feedback = success ? null : 'contact.error');
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.textTheme;
    final colors = context.etbalyColors;
    final dark = context.isDarkMode;
    final copied = _feedback == 'contact.copied';
    final accent = dark ? const Color(0xff8ee7bd) : const Color(0xff106547);
    final tint = dark ? const Color(0xff183b32) : const Color(0xffe5f5eb);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return SingleChildScrollView(
        child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              DecoratedBox(
                decoration: BoxDecoration(
                    color: tint, borderRadius: BorderRadius.circular(17)),
                child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Image.asset(AppAssets.whatsapp,
                        width: 29, height: 29, excludeFromSemantics: true)),
              ),
              const SizedBox(width: 14),
              Expanded(
                  child: Semantics(
                      header: true,
                      child: Text(context.tr('contact.title'),
                          style: theme.headlineSmall?.copyWith(
                              color: colors.textMain,
                              fontWeight: FontWeight.w800)))),
            ]),
            const SizedBox(height: 14),
            Text(context.tr('contact.purpose'),
                style: theme.bodyMedium
                    ?.copyWith(color: colors.textMuted, height: 1.55)),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                  color: colors.bgMain,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.borderSubtle)),
              child: Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Semantics(
                          liveRegion: true,
                          child: Text(
                              context.tr(
                                  copied ? 'contact.copied' : 'contact.number'),
                              style: theme.labelMedium?.copyWith(
                                  color: copied ? accent : colors.textMuted))),
                      const SizedBox(height: 4),
                      SelectableText(_number,
                          textDirection: TextDirection.ltr,
                          style: theme.titleLarge?.copyWith(
                              fontFamily: 'Sora',
                              color: colors.textMain,
                              fontWeight: FontWeight.w700)),
                    ])),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(
                      backgroundColor: tint,
                      foregroundColor: accent,
                      minimumSize: const Size.square(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13))),
                  tooltip: context.tr('contact.copy'),
                  onPressed: _copy,
                  icon: AnimatedSwitcher(
                      duration: duration,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                          copied ? Icons.check_rounded : Icons.copy_rounded,
                          key: ValueKey(copied),
                          size: 21)),
                ),
              ]),
            ),
            if (_feedback != null && !copied)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                      liveRegion: true,
                      child: Text(context.tr(_feedback!),
                          style: theme.bodyMedium
                              ?.copyWith(color: context.colors.error)))),
            const SizedBox(height: 16),
            FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 54),
                    backgroundColor: dark
                        ? const Color(0xff95e8b9)
                        : const Color(0xff146545),
                    foregroundColor:
                        dark ? const Color(0xff0b3020) : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    textStyle: theme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(context.tr('contact.open')),
                onPressed: _opening ? null : _open),
          ]),
    ));
  }
}
