part of '../screens/home_page.dart';

class _HomeWebHeroState extends State<_HomeWebHero>
    with SingleTickerProviderStateMixin {
  bool _celebrating = false;
  bool _hasTappedLogo = false;
  final _logoKey = GlobalKey();
  late final AnimationController _accent;
  Timer? _repeat;

  @override
  void initState() {
    super.initState();
    _accent = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (enabled == (_repeat != null)) return;
    if (enabled) {
      _accent.forward(from: 0);
      _repeat = Timer.periodic(const Duration(milliseconds: 4200), (_) {
        if (WidgetsBinding.instance.lifecycleState ==
            AppLifecycleState.resumed) {
          _accent.forward(from: 0);
        }
      });
    } else {
      _repeat?.cancel();
      _repeat = null;
      _accent.reset();
    }
  }

  @override
  void dispose() {
    _repeat?.cancel();
    _accent.dispose();
    super.dispose();
  }

  Widget _highlightTitle(Widget title) {
    final base = context.etbalyColors.textMain;
    final gold =
        context.isDarkMode ? const Color(0xffffcc70) : const Color(0xff94480d);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
        animation: _accent,
        child: title,
        builder: (_, child) {
          final t = const Interval(0, .72, curve: Curves.easeInOut)
              .transform(_accent.value);
          if (t <= 0 || t >= 1) return child!;
          return ShaderMask(
              key: const ValueKey('hero-title-sheen'),
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) {
                final center = (rtl ? 1 - t : t) * 1.6 - .3;
                final band = Rect.fromLTWH(
                    rect.left + (center - .30) * rect.width,
                    rect.top,
                    rect.width * .6,
                    rect.height);
                return LinearGradient(
                    colors: [base, gold, gold, base],
                    stops: const [0, .38, .62, 1]).createShader(band);
              },
              child: child);
        });
  }

  void _celebrate() {
    if (!_hasTappedLogo) setState(() => _hasTappedLogo = true);
    if (_celebrating || MediaQuery.disableAnimationsOf(context)) return;
    final box = _logoKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    _celebrating = true;
    _triggerFireworks(context, box.localToGlobal(box.size.center(Offset.zero)),
        onDone: () => _celebrating = false);
  }

  @override
  Widget build(BuildContext context) {
    return StudioCover(
      image: AppAssets.studioDesk(isDark: context.isDarkMode),
      title: context.tr('home.team'),
      titleEffect: (title) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: _repeat == null ? title : _highlightTitle(title),
      ),
      description: context.tr('home.intro'),
      imageOverlay: LayoutBuilder(builder: (context, box) {
        // Both photographs frame the laptop mark at the same position.
        // Apply the same centered cover crop as Image.asset.
        final scale = math.max(box.maxWidth / 1672, box.maxHeight / 941);
        final center = Offset(box.maxWidth / 2 + (.253 - .5) * 1672 * scale,
            box.maxHeight / 2 + (.355 - .5) * 941 * scale);
        final logoDiameter = 200 * scale;
        final size = math.max<double>(48, logoDiameter * 1.5);
        return Stack(children: [
          Positioned.fromRect(
              rect: Rect.fromCenter(center: center, width: size, height: size),
              child: Tooltip(
                  key: _logoKey,
                  message: context.tr('home.celebrate'),
                  child: Semantics(
                      button: true,
                      child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _celebrate,
                              child: _hasTappedLogo
                                  ? null
                                  : _LogoTapHint(diameter: logoDiameter)))))),
        ]);
      }),
      actions: [
        _HeroActionButton(
            label: context.tr('home.meet'),
            arrowMotion: _repeat == null ? null : _accent,
            onTap: () => context.go(AppRoutes.about)),
        _HeroActionButton(
            label: context.tr('navigation.careers'),
            outlined: true,
            onTap: () => context.go(AppRoutes.careers)),
      ],
    );
  }
}

class _LogoTapHint extends StatefulWidget {
  const _LogoTapHint({required this.diameter});

  final double diameter;

  @override
  State<_LogoTapHint> createState() => _LogoTapHintState();
}

class _LogoTapHintState extends State<_LogoTapHint>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  (bool, bool)? _appearance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final appearance = (context.isDarkMode, reducedMotion);
    if (_appearance == appearance) return;
    _appearance = appearance;
    _pulse.reset();
    if (!reducedMotion) _pulse.repeat(count: 3);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final ring = dark ? const Color(0xffffd77d) : const Color(0xff6335ad);
    final diameter = widget.diameter;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _pulse,
        child: CustomPaint(
          key: const ValueKey('home-logo-pointer'),
          size: const Size.square(23),
          painter: _TapPointerPainter(dark: dark),
        ),
        builder: (context, pointer) {
          final t = _pulse.isAnimating ? _pulse.value : 0.0;
          final approach = Curves.easeInOut.transform(math.sin(math.pi * t));
          final offset = diameter * .46 - 4 * approach;
          return Stack(alignment: Alignment.center, children: [
            if (_pulse.isAnimating)
              Container(
                key: const ValueKey('home-logo-pulse'),
                width: diameter * (1 + .45 * t),
                height: diameter * (1 + .45 * t),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ring.withValues(alpha: math.sin(math.pi * t) * .85),
                    width: 1.7,
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(offset, offset),
              child: Transform.scale(scale: 1 - .12 * approach, child: pointer),
            ),
          ]);
        },
      ),
    );
  }
}

class _TapPointerPainter extends CustomPainter {
  const _TapPointerPainter({required this.dark});
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final pointer = Path()
      ..moveTo(4, 2)
      ..lineTo(20, 12)
      ..lineTo(13.2, 13.6)
      ..lineTo(16.7, 20)
      ..lineTo(13, 22)
      ..lineTo(9.5, 15.5)
      ..lineTo(5.2, 20)
      ..close();
    canvas.drawShadow(pointer, Colors.black87, 2, false);
    canvas.drawPath(
        pointer,
        Paint()
          ..color = dark ? const Color(0xffffdc8b) : const Color(0xff422476));
    canvas.drawPath(
        pointer,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..color = dark ? const Color(0xff2b1939) : Colors.white);
  }

  @override
  bool shouldRepaint(_TapPointerPainter oldDelegate) =>
      oldDelegate.dark != dark;
}
