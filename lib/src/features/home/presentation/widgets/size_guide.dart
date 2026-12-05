part of '../screens/home_page.dart';

enum _CanvasFormat {
  wide(16, 9, Icons.crop_landscape_rounded),
  tall(9, 16, Icons.crop_portrait_rounded),
  square(1, 1, Icons.crop_square_rounded);

  const _CanvasFormat(this.x, this.y, this.icon);
  final int x, y;
  final IconData icon;
}

class _SizeGuide extends StatefulWidget {
  const _SizeGuide();

  @override
  State<_SizeGuide> createState() => _SizeGuideState();
}

class _SizeGuideState extends State<_SizeGuide> {
  _CanvasFormat _format = _CanvasFormat.wide;
  int _shortEdge = 1080;
  bool? _copied;

  String get _dimensions {
    final unit = _shortEdge ~/ math.min(_format.x, _format.y);
    return '${unit * _format.x} × ${unit * _format.y}';
  }

  Future<void> _copy() async {
    final dimensions = _dimensions;
    final result = await CopyService.instance.copy('$dimensions px');
    if (mounted && dimensions == _dimensions) {
      setState(() => _copied = result.isRight());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final copied = _copied ?? false;
    final type = context.textTheme;
    final accent = context.isDarkMode ? colors.goldLight : colors.primaryDark;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
          header: true,
          child: Text(context.tr('sizes.title'),
              style: type.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
      const SizedBox(height: 10),
      Material(
          color: colors.bgCard,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.borderSubtle)),
          clipBehavior: Clip.antiAlias,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ColoredBox(
                color: colors.bgSubtle,
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(context.tr('sizes.dimensions'),
                                style: type.labelLarge
                                    ?.copyWith(color: colors.textMuted)),
                            const SizedBox(height: 6),
                            Semantics(
                                liveRegion: true,
                                child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(_dimensions,
                                        textDirection: TextDirection.ltr,
                                        style: type.headlineSmall?.copyWith(
                                            fontFamily: 'Sora',
                                            fontWeight: FontWeight.w700,
                                            color: colors.textMain)))),
                          ])),
                      const SizedBox(width: 12),
                      ExcludeSemantics(
                          child: TweenAnimationBuilder<double>(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : AppDurations.normal,
                        curve: Curves.easeOutCubic,
                        tween: Tween(end: _format.x / _format.y),
                        builder: (_, ratio, child) => CustomPaint(
                            size: const Size(90, 70),
                            painter: _CanvasDiagram(ratio, accent),
                            child: child),
                        child: SizedBox(
                            width: 90,
                            height: 70,
                            child: Center(
                                child: Text('${_format.x}:${_format.y}',
                                    textDirection: TextDirection.ltr,
                                    style: type.labelSmall?.copyWith(
                                        color: colors.textMain,
                                        fontWeight: FontWeight.bold)))),
                      )),
                    ]))),
            Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        for (final format in _CanvasFormat.values)
                          ChoiceChip(
                            avatar: Icon(format.icon,
                                size: 16,
                                color: _format == format
                                    ? const Color(0xff342709)
                                    : colors.textMuted),
                            showCheckmark: false,
                            selected: _format == format,
                            backgroundColor: colors.bgCard,
                            selectedColor: const Color(0xfff5d78a),
                            label: Text(context.tr('sizes.${format.name}')),
                            labelStyle: type.labelLarge?.copyWith(
                                color: _format == format
                                    ? const Color(0xff342709)
                                    : colors.textMain),
                            onSelected: (_) => setState(() {
                              _format = format;
                              _copied = null;
                            }),
                          ),
                      ]),
                      const SizedBox(height: 8),
                      Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            PopupMenuButton<int>(
                                tooltip: context.tr('sizes.edge'),
                                initialValue: _shortEdge,
                                onSelected: (value) => setState(() {
                                      _shortEdge = value;
                                      _copied = null;
                                    }),
                                itemBuilder: (_) => [
                                      for (final edge in const [
                                        720,
                                        1080,
                                        1440
                                      ])
                                        PopupMenuItem(
                                            value: edge,
                                            child: Text('$edge px',
                                                textDirection:
                                                    TextDirection.ltr))
                                    ],
                                child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(minHeight: 48),
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(context.tr('sizes.edge'),
                                                    style: type.labelSmall
                                                        ?.copyWith(
                                                            color: colors
                                                                .textMuted)),
                                                Text('$_shortEdge px',
                                                    textDirection:
                                                        TextDirection.ltr,
                                                    style: type.labelLarge)
                                              ]),
                                          const Icon(
                                              Icons.arrow_drop_down_rounded),
                                        ]))),
                            OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                    foregroundColor: accent),
                                onPressed: _copy,
                                icon: Icon(
                                    copied
                                        ? Icons.check_rounded
                                        : Icons.copy_rounded,
                                    size: 17),
                                label: Text(context.tr(
                                    copied ? 'sizes.copied' : 'sizes.copy'))),
                          ]),
                      if (_copied == false)
                        Semantics(
                            liveRegion: true,
                            child: Text(context.tr('sizes.copyError'))),
                    ])),
          ])),
    ]);
  }
}

class _CanvasDiagram extends CustomPainter {
  const _CanvasDiagram(this.ratio, this.color);
  final double ratio;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = color.withValues(alpha: .12);
    for (double x = 5; x < size.width; x += 10) {
      for (double y = 5; y < size.height; y += 10) {
        canvas.drawCircle(Offset(x, y), 1, grid);
      }
    }
    final height = math.min(size.height - 12, (size.width - 12) / ratio);
    final frame = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: height * ratio,
        height: height);
    canvas.drawRect(frame, Paint()..color = color.withValues(alpha: .08));
    canvas.drawRect(
        frame,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    final handle = Paint()..color = color;
    for (final corner in [
      frame.topLeft,
      frame.topRight,
      frame.bottomLeft,
      frame.bottomRight
    ]) {
      canvas.drawRect(
          Rect.fromCenter(center: corner, width: 4, height: 4), handle);
    }
  }

  @override
  bool shouldRepaint(_CanvasDiagram old) =>
      old.ratio != ratio || old.color != color;
}
