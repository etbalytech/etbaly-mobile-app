import 'dart:math' as math;

import 'package:etbaly/src/imports/core_imports.dart';
import 'package:etbaly/src/theme/etbaly_colors.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

part '../widgets/home_web_hero.dart';
part '../widgets/home_web_hero_state.dart';
part '../widgets/hero_action_button.dart';
part '../widgets/hero_brand_badge.dart';
part '../widgets/hero_glow.dart';
part '../widgets/hero_background_painter.dart';
part '../widgets/hero_fireworks.dart';
part '../widgets/careers_banner_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    PaintingBinding.instance.imageCache.maximumSizeBytes = 120 << 20;

    return EtbalyPage(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
      separatorHeight: 0,
      children: const [
        _HomeWebHero(),
        _CareersBannerSection(),
      ],
    );
  }
}
