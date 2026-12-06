// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:etbaly/src/imports/core_imports.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../shared/widgets/studio_cover.dart';
import '../../../../shared/widgets/studio_topics.dart';
import '../../data/about_data.dart';
import '../../data/about_repository.dart';
import '../widgets/team_portrait.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _teamKey = GlobalKey();
  final _storyKey = GlobalKey();

  // The CEO profile and the team are edited from the dashboard, so they are
  // loaded from the API (like the website) instead of being bundled in the app.
  CeoProfile _ceo = CeoProfile.fallback;
  List<TeamMember>? _team;
  bool _teamLoading = true;
  bool _teamFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Show the last known data right away, then refresh from the server.
    final cachedCeo = await AboutRepository.cachedCeoProfile();
    final cachedTeam = await AboutRepository.cachedTeam();
    if (!mounted) return;
    setState(() {
      if (cachedCeo != null) _ceo = cachedCeo;
      if (cachedTeam != null) {
        _team = cachedTeam;
        _teamLoading = false;
      }
    });
    await Future.wait([_refreshCeo(), _refreshTeam()]);
  }

  Future<void> _refreshCeo() async {
    try {
      final profile = await AboutRepository.fetchCeoProfile();
      if (!mounted || profile == null) return;
      setState(() => _ceo = profile);
    } catch (_) {
      // Keep the cached profile (or the defaults) when the server is unreachable.
    }
  }

  Future<void> _refreshTeam() async {
    if (_team == null) {
      setState(() {
        _teamLoading = true;
        _teamFailed = false;
      });
    }
    try {
      final team = await AboutRepository.fetchTeam();
      if (!mounted) return;
      setState(() {
        _team = team;
        _teamLoading = false;
        _teamFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _teamLoading = false;
        // Only an error when there is nothing (not even a cached team) to show.
        _teamFailed = _team == null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    void jump(GlobalKey key) {
      final target = key.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic);
      }
    }

    return Material(
        color: context.etbalyColors.bgMain,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
              child: Center(
                  child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StudioCover(
                        image:
                            AppAssets.studioBrand(isDark: context.isDarkMode),
                        title: context.tr('agency.title'),
                        description: context.tr('agency.intro'),
                        actions: [
                          FilledButton(
                              onPressed: () => jump(_teamKey),
                              style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xfff5d78a),
                                  foregroundColor: const Color(0xff281e1d)),
                              child: Text(context.tr('agency.team'))),
                          TextButton(
                              onPressed: () => jump(_storyKey),
                              style: TextButton.styleFrom(
                                  foregroundColor:
                                      context.etbalyColors.textMain),
                              child: Text(context.tr('agency.story'))),
                        ]),
                    const SizedBox(height: 24),
                    const StudioTopics(
                        titleKey: 'agency.process',
                        prefix: 'agency',
                        topics: [
                          ('write', Icons.edit_note_rounded),
                          ('design', Icons.palette_outlined),
                          ('video', Icons.movie_outlined)
                        ]),
                    const SizedBox(height: 28),
                    KeyedSubtree(key: _storyKey, child: const _StorySection()),
                    const SizedBox(height: 26),
                    _ValuesSection(),
                    const SizedBox(height: 26),
                    KeyedSubtree(
                        key: _teamKey,
                        child: _CeoProfileSection(profile: _ceo)),
                    const SizedBox(height: 26),
                    _TeamSection(
                        team: _team,
                        loading: _teamLoading,
                        failed: _teamFailed,
                        onRetry: _refreshTeam),
                    const SizedBox(height: 16),
                    const EtbalyPrivacyLink(),
                  ],
                )),
          ))),
        ));
  }
}

class _StorySection extends StatelessWidget {
  const _StorySection();

  @override
  Widget build(BuildContext context) {
    return _PlainSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _SectionTitle(
            title: 'auto.t_b445aa7f5a'.tr(),
            highlight: 'auto.t_634987483b'.tr(),
            centered: true,
          ),
          SizedBox(height: 18.h),
          _MutedText(
            'auto.t_0952aae8e7'.tr(),
            centered: true,
          ),
          SizedBox(height: 18.h),
          _Timeline(items: [
            _TimelineItem('2014', 'auto.t_6db098f663'.tr()),
            _TimelineItem('2017', 'auto.t_11c1be824a'.tr()),
            _TimelineItem('auto.t_b76444a321'.tr(), 'auto.t_f3a6c65ac2'.tr()),
          ]),
          SizedBox(height: 22.h),
          _StoryMetaStats(),
          ExpansionTile(
            title: Text(context.tr('agency.figures')),
            children: [
              for (final (value, label) in const [
                ('400,000+', 'auto.t_12b1d6581c'),
                ('12+', 'auto.t_07caf2cbc5'),
                ('93%', 'auto.t_a8500d6236')
              ])
                ListTile(
                    title: Text(context.tr(label)),
                    trailing: Text(value, textDirection: TextDirection.ltr)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ValuesSection extends StatelessWidget {
  const _ValuesSection();

  @override
  Widget build(BuildContext context) {
    return _PlainSection(
      child: Column(
        children: [
          _Badge(icon: Icons.diamond_rounded, label: 'auto.t_b562a738ca'.tr()),
          SizedBox(height: 14.h),
          _SectionTitle(
            title: 'auto.t_2854acd0e9'.tr(),
            highlight: 'auto.t_2617826e9c'.tr(),
            centered: true,
          ),
          SizedBox(height: 10.h),
          _MutedText(
            'auto.t_b031255ba6'.tr(),
            centered: true,
          ),
          SizedBox(height: 18.h),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10.r,
            crossAxisSpacing: 10.r,
            childAspectRatio: 0.82,
            children: [
              _ValueCard(
                icon: Icons.lightbulb_rounded,
                color: Color(0xFFD4AF37),
                title: 'auto.t_d6b172e114'.tr(),
                desc: 'auto.t_935c389ce7'.tr(),
              ),
              _ValueCard(
                icon: Icons.visibility_rounded,
                color: Color(0xFF63B3ED),
                title: 'auto.t_6cdd38ff07'.tr(),
                desc: 'auto.t_f757bd831b'.tr(),
              ),
              _ValueCard(
                icon: Icons.trending_up_rounded,
                color: Color(0xFF68D391),
                title: 'auto.t_2d00bef233'.tr(),
                desc: 'auto.t_b658e0aef8'.tr(),
              ),
              _ValueCard(
                icon: Icons.handshake_rounded,
                color: Color(0xFFF6AD55),
                title: 'auto.t_2cd92ecc4c'.tr(),
                desc: 'auto.t_cc9c1b113f'.tr(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeamSection extends StatelessWidget {
  const _TeamSection({
    required this.team,
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final List<TeamMember>? team;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    final colors = context.etbalyColors;
    final members = team ?? const <TeamMember>[];

    // Tapping a photo opens the full-screen viewer; the user can swipe through
    // all the team photos from there. Members without a photo are not tappable.
    final viewerImages = <EtbalyViewerImage>[];
    final viewerIndex = <int, int>{};
    for (var i = 0; i < members.length; i++) {
      final provider = teamPortraitProvider(members[i].avatar);
      if (provider == null) continue;
      viewerIndex[i] = viewerImages.length;
      viewerImages.add(EtbalyViewerImage(
        provider: provider,
        title: members[i].name(isAr),
        subtitle: members[i].role(isAr),
        heroTag: 'team-avatar-$i',
      ));
    }

    Widget stateBox({required Widget child}) => Padding(
          padding: EdgeInsets.symmetric(vertical: 26.h),
          child: Center(child: child),
        );

    return _PlainSection(
      child: Column(
        children: [
          _Badge(icon: Icons.groups_2_rounded, label: 'auto.t_3f01048980'.tr()),
          SizedBox(height: 14.h),
          _SectionTitle(
            title: 'auto.t_c6acefe39a'.tr(),
            highlight: 'auto.t_a13b57d943'.tr(),
            centered: true,
          ),
          SizedBox(height: 10.h),
          _MutedText(
            'auto.t_026f598165'.tr(),
            centered: true,
          ),
          SizedBox(height: 18.h),
          if (loading && team == null)
            stateBox(
              child: CircularProgressIndicator(
                color: colors.gold,
                strokeWidth: 2.5,
              ),
            )
          else if (failed)
            stateBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.wifi_off_rounded,
                      color: colors.textLight, size: 30.sp),
                  SizedBox(height: 10.h),
                  Text(
                    isAr
                        ? 'فشل تحميل بيانات الفريق'
                        : 'Failed to load the team',
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium
                        ?.copyWith(color: colors.textMuted),
                  ),
                  SizedBox(height: 12.h),
                  OutlinedButton.icon(
                    onPressed: onRetry,
                    icon: Icon(Icons.refresh_rounded, size: 18.sp),
                    label: Text(isAr ? 'إعادة المحاولة' : 'Try again'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.goldForeground,
                      side:
                          BorderSide(color: colors.gold.withValues(alpha: 0.5)),
                    ),
                  ),
                ],
              ),
            )
          else if (members.isEmpty)
            stateBox(
              child: Text(
                isAr
                    ? 'لا يوجد أعضاء فريق حتى الآن'
                    : 'No team members have been added yet',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium
                    ?.copyWith(color: colors.textMuted),
              ),
            )
          else
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12.r,
              crossAxisSpacing: 12.r,
              childAspectRatio: 0.78,
              children: [
                for (var i = 0; i < members.length; i++)
                  _TeamCard(
                    name: members[i].name(isAr),
                    role: members[i].role(isAr),
                    avatar: members[i].avatar,
                    heroTag:
                        viewerIndex.containsKey(i) ? 'team-avatar-$i' : null,
                    onTap: viewerIndex.containsKey(i)
                        ? () => showEtbalyImageViewer(
                              context,
                              images: viewerImages,
                              initialIndex: viewerIndex[i]!,
                            )
                        : null,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CeoProfileSection extends StatelessWidget {
  const _CeoProfileSection({required this.profile});

  final CeoProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final isAr = context.locale.languageCode == 'ar';
    final nameHighlight = profile.nameHighlight(isAr);

    return _PlainSection(
      child: Column(
        children: [
          _RoleLabel(label: profile.title(isAr)),
          SizedBox(height: 14.h),
          _CeoPortraitCard(profile: profile),
          SizedBox(height: 20.h),
          Text.rich(
            TextSpan(
              text: profile.nameMain(isAr),
              children: [
                if (nameHighlight.isNotEmpty)
                  TextSpan(
                    text: ' $nameHighlight',
                    style: TextStyle(color: context.goldForeground),
                  ),
              ],
            ),
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium?.copyWith(
              color: colors.textMain,
              fontWeight: FontWeight.w900,
              height: 1.08,
            ),
          ),
          SizedBox(height: 14.h),
          _MutedText(
            profile.bio(isAr),
            centered: true,
          ),
          SizedBox(height: 18.h),
          _Checklist(items: [
            for (final h in profile.highlights)
              _CheckItem(h.text(isAr), h.color),
          ]),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: colors.bgCard.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: colors.gold.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < profile.stats.length; i++) ...[
                  if (i > 0) _VerticalDivider(),
                  Expanded(
                    child: _MiniMetric(
                      value: profile.stats[i].num,
                      label: profile.stats[i].label(isAr),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              profile.signature(isAr),
              style: context.textTheme.labelMedium?.copyWith(
                color: context.goldForeground,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CeoPortraitCard extends StatelessWidget {
  const _CeoPortraitCard({required this.profile});

  final CeoProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final isAr = context.locale.languageCode == 'ar';
    final bundledPortrait = Image.asset(
      AppAssets.aboutCeo,
      fit: BoxFit.cover,
      alignment: Alignment.center,
    );

    final provider =
        teamPortraitProvider(profile.avatar) ?? AssetImage(AppAssets.aboutCeo);
    const heroTag = 'ceo-portrait';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: () => showEtbalyImageViewer(
            context,
            images: [
              EtbalyViewerImage(
                provider: provider,
                title: profile.name(isAr),
                subtitle: profile.title(isAr),
                heroTag: heroTag,
              ),
            ],
          ),
          child: Hero(
            tag: heroTag,
            child: Container(
              width: 260.w,
              height: 260.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: colors.gold.withValues(alpha: 0.55)),
                boxShadow: [
                  BoxShadow(
                    color: colors.gold.withValues(alpha: 0.12),
                    blurRadius: 34.r,
                    offset: Offset(0.w, 18.h),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              // The portrait is managed from the dashboard; the bundled photo is
              // used for the default value and whenever the uploaded one fails to load.
              child: _RemoteImage(
                path: profile.avatar,
                bundledPaths: const {CeoProfile.defaultAvatar},
                fallback: bundledPortrait,
                alignment: Alignment.center,
              ),
            ),
          ),
        ),
        Positioned(
          top: 34.h,
          left: -18.w,
          child: _FloatingBadge(
              icon: Icons.work_rounded, label: profile.projectBadge(isAr)),
        ),
        Positioned(
          bottom: 28.h,
          right: -18.w,
          child: _FloatingBadge(
              icon: Icons.timeline_rounded,
              label: '${profile.expNum} ${profile.expLabel(isAr)}'),
        ),
      ],
    );
  }
}

class _PlainSection extends StatelessWidget {
  const _PlainSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, child: child);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: colors.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(color: colors.gold.withValues(alpha: 0.26)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.goldForeground, size: 16.sp),
          SizedBox(width: 8.w),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: context.goldForeground,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.highlight,
    this.centered = false,
  });

  final String title;
  final String highlight;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Text.rich(
      TextSpan(
        text: '$title ',
        children: [
          TextSpan(
              text: highlight, style: TextStyle(color: context.goldForeground)),
        ],
      ),
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: context.textTheme.titleLarge?.copyWith(
        color: colors.textMain,
        fontWeight: FontWeight.w900,
        height: 1.18,
      ),
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text, {this.centered = false});

  final String text;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.etbalyColors.textMuted,
        height: 1.68,
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: context.etbalyColors.bgCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.gold.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(color: Color(0x55000000), blurRadius: 18.r),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.goldForeground, size: 15.sp),
          SizedBox(width: 6.w),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: colors.textMain,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.items});

  final List<_CheckItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                children: [
                  Container(
                    width: 10.w,
                    height: 10.h,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: item.color.withValues(alpha: 0.38),
                          blurRadius: 10.r,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      item.label,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.etbalyColors.textMuted,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _CheckItem {
  _CheckItem(this.label, this.color);

  final String label;
  final Color color;
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Column(
      children: [
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            color: context.goldForeground,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.w,
      height: 42.h,
      color: context.etbalyColors.gold.withValues(alpha: 0.18),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.items});

  final List<_TimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 430.w),
        child: Stack(
          children: [
            PositionedDirectional(
              top: 7.h,
              bottom: 7.h,
              start: 7.w,
              child: Container(
                width: 2.w,
                decoration: BoxDecoration(
                  color: colors.gold.withValues(alpha: 0.7),
                  boxShadow: [
                    BoxShadow(
                      color: colors.gold.withValues(alpha: 0.26),
                      blurRadius: 12.r,
                    ),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  _TimelineRow(item: items[i], index: i),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem {
  _TimelineItem(this.year, this.label);

  final String year;
  final String label;
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.item, required this.index});

  final _TimelineItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final dotColor = switch (index) {
      1 => Color(0xFF63B3ED),
      2 => Color(0xFF68D391),
      _ => colors.gold,
    };
    final isActive = item.year == 'auto.t_b76444a321'.tr();
    return Padding(
      padding: EdgeInsets.only(bottom: index == 2 ? 0 : 16),
      child: Row(children: [
        Container(
            width: 16.w,
            height: 16.w,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? dotColor : colors.bgCard,
                border: Border.all(color: dotColor, width: 2))),
        const SizedBox(width: 10),
        Text(item.year,
            style: context.textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(width: 12),
        Expanded(
            child: Text(item.label,
                style: context.textTheme.bodyMedium?.copyWith(height: 1.45))),
      ]),
    );
  }
}

class _StoryMetaStats extends StatelessWidget {
  const _StoryMetaStats();

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: 18.h),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.gold.withValues(alpha: 0.16)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StoryMetaItem(
              icon: Icons.calendar_month_rounded,
              label: 'auto.t_01e2eb192c'.tr(),
              value: '2014',
            ),
          ),
          Expanded(
            child: _StoryMetaItem(
              icon: Icons.location_on_rounded,
              label: 'auto.t_e149f9e84f'.tr(),
              value: 'auto.t_19c155b158'.tr(),
            ),
          ),
          Expanded(
            child: _StoryMetaItem(
              icon: Icons.groups_rounded,
              label: 'auto.t_59be02cd45'.tr(),
              value: 'auto.t_6c872d9623'.tr(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryMetaItem extends StatelessWidget {
  const _StoryMetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38.w,
          height: 38.h,
          decoration: BoxDecoration(
            color: colors.bgCard.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.gold.withValues(alpha: 0.28)),
          ),
          child: Icon(icon, color: colors.gold, size: 19.sp),
        ),
        SizedBox(height: 8.h),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.textMuted,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 3.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.textMain,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Container(
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: colors.bgCard.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Container(
              width: 32.w,
              height: 32.h,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9.r),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Icon(icon, color: color, size: 18.sp),
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: colors.textMain,
                        fontWeight: FontWeight.w900,
                        fontSize: 14.sp,
                        height: 1.12,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      desc,
                      maxLines: 5,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                        height: 1.25,
                        fontSize: 11.6.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleLabel extends StatelessWidget {
  const _RoleLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            color: colors.gold,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: colors.gold.withValues(alpha: 0.5), blurRadius: 12.r),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: colors.gold,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

/// An image stored on the website (relative path, http(s) URL or `data:` URI).
/// Shows [fallback] while unavailable or when it cannot be loaded.
class _RemoteImage extends StatelessWidget {
  const _RemoteImage({
    required this.path,
    required this.fallback,
    this.bundledPaths = const {},
    this.alignment = Alignment.center,
  });

  final String path;
  final Widget fallback;

  /// Paths that are shipped inside the app and can be shown without a request.
  final Set<String> bundledPaths;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final trimmed = path.trim();
    if (trimmed.isEmpty || bundledPaths.contains(trimmed)) return fallback;

    if (trimmed.startsWith('data:')) {
      final comma = trimmed.indexOf(',');
      if (comma < 0) return fallback;
      try {
        return Image.memory(
          base64Decode(trimmed.substring(comma + 1)),
          fit: BoxFit.cover,
          alignment: alignment,
          errorBuilder: (_, __, ___) => fallback,
        );
      } catch (_) {
        return fallback;
      }
    }

    return CachedNetworkImage(
      imageUrl: AboutRepository.assetUrl(trimmed),
      fit: BoxFit.cover,
      alignment: alignment,
      fadeInDuration: const Duration(milliseconds: 250),
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({
    required this.name,
    required this.role,
    required this.avatar,
    this.onTap,
    this.heroTag,
  });

  final String name;
  final String role;
  final String avatar;

  /// Opens the photo full screen; `null` when the member has no photo.
  final VoidCallback? onTap;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    Widget photo = Container(
      width: 64.w,
      height: 64.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.gold.withValues(alpha: 0.24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: _RemoteImage(
        path: avatar,
        alignment: Alignment.topCenter,
        // No photo (or it failed to load): the member's initial, like the website.
        fallback: ColoredBox(
          color: colors.gold.withValues(alpha: 0.14),
          child: Center(
            child: Text(
              name.isEmpty ? '' : name.characters.first,
              style: context.textTheme.titleLarge?.copyWith(
                color: colors.gold,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
    if (heroTag != null) photo = Hero(tag: heroTag!, child: photo);
    if (onTap != null) {
      photo = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            photo,
            // Small hint that the photo can be enlarged.
            PositionedDirectional(
              end: -2.w,
              bottom: -2.w,
              child: Container(
                width: 22.w,
                height: 22.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.gold,
                  border: Border.all(color: colors.bgCard, width: 2),
                ),
                child: Center(
                  child: Icon(Icons.zoom_in_rounded,
                      color: Colors.black, size: 14.sp),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: colors.bgCard.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.borderColor.withValues(alpha: 0.38)),
      ),
      child: Column(
        children: [
          photo,
          SizedBox(height: 9.h),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleSmall?.copyWith(
              color: colors.textMain,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            role,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelSmall?.copyWith(
              color: colors.gold,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          SizedBox(height: 8.h),
          Container(
              height: 2,
              width: 38.w,
              color: colors.gold.withValues(alpha: 0.55)),
        ],
      ),
    );
  }
}
