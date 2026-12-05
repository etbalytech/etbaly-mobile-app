import 'dart:async';
import 'dart:math' as math;

import 'package:etbaly/src/imports/core_imports.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../agency/data/agency_service.dart';
import '../../../../shared/widgets/studio_cover.dart';
import '../../../../shared/widgets/studio_topics.dart';

part '../widgets/home_web_hero.dart';
part '../widgets/home_web_hero_state.dart';
part '../widgets/hero_action_button.dart';
part '../widgets/hero_fireworks.dart';
part '../widgets/careers_banner_section.dart';
part '../widgets/home_tools.dart';
part '../widgets/agency_services.dart';
part '../widgets/size_guide.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.scrollController});
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return Material(
        color: context.etbalyColors.bgMain,
        child: SafeArea(
          top: false,
          child: Center(
              child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const _HomeWebHero(),
                  const SizedBox(height: 24),
                  const _AgencyServices(),
                  const SizedBox(height: 24),
                  const _SizeGuide(),
                  const SizedBox(height: 24),
                  const StudioTopics(
                      titleKey: 'ideas.title',
                      prefix: 'ideas',
                      topics: [
                        ('product', Icons.inventory_2_outlined),
                        ('event', Icons.event_outlined),
                        ('team', Icons.groups_outlined),
                      ]),
                  const SizedBox(height: 24),
                  Semantics(
                      header: true,
                      child: Text(context.tr('home.tools'),
                          style: context.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800))),
                  const SizedBox(height: 12),
                  const _HomeTools(),
                  const _CareersBannerSection(),
                ]),
          )),
        ));
  }
}
