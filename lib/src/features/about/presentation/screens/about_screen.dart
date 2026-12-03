// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'dart:convert';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:etbaly/src/imports/core_imports.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/about_data.dart';
import '../../data/about_repository.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  // The CEO profile and the team are edited from the dashboard, so they are
  // loaded from the API (like the website) instead of being bundled in the app.
  CeoProfile _ceo = CeoProfile.fallback;
  List<TeamMember>? _team;
  bool _teamLoading = true;
  bool _teamFailed = false;

  bool get _isArabic => context.locale.languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 9),
    )..repeat();
    _load();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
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
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: context.etbalyColors.bgMain,
        body: SafeArea(
          top: false,
          child: AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              return CustomScrollView(
                physics: BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: CustomPaint(
                      painter: _AboutBackgroundPainter(
                        progress: _floatController.value,
                        bgTop: context.etbalyColors.bgMain,
                        bgMid: context.etbalyColors.bgSecondary,
                        bgBottom: context.etbalyColors.bgMain,
                      ),
                      child: child!,
                    ),
                  ),
                ],
              );
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(18.w, 22.h, 18.w, 34.h),
              child: Column(
                children: [
                  _HeroSection(progress: _floatController),
                  SizedBox(height: 28.h),
                  _StorySection(),
                  SizedBox(height: 28.h),
                  _ValuesSection(),
                  SizedBox(height: 28.h),
                  _CeoProfileSection(profile: _ceo),
                  SizedBox(height: 28.h),
                  _TeamSection(
                    team: _team,
                    loading: _teamLoading,
                    failed: _teamFailed,
                    onRetry: _refreshTeam,
                  ),
                  SizedBox(height: 28.h),
                  const EtbalyPrivacyLink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    final isWide = context.width >= 720;

    if (isWide) {
      return _DesktopAboutHero(progress: progress)
          .animate()
          .fadeIn(duration: Duration(milliseconds: 520))
          .slideY(
            begin: 0.08,
            duration: Duration(milliseconds: 520),
          );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.bgCard,
            colors.bgSecondary,
            colors.bgSubtle,
          ],
        ),
        border: Border.all(color: colors.primaryLight.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 34.r,
            offset: Offset(0.w, 18.h),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _HeroCardPainter())),
          Padding(
            padding: EdgeInsets.fromLTRB(22.w, 28.h, 22.w, 22.h),
            child: Column(
              children: [
                _Badge(
                    icon: Icons.groups_rounded,
                    label: 'auto.t_629d28fb52'.tr()),
                SizedBox(height: 20.h),
                Text.rich(
                  TextSpan(
                    text: 'auto.t_872cef8970'.tr(),
                    children: [
                      TextSpan(
                        text: 'auto.t_2407ba25b1'.tr(),
                        style: TextStyle(color: colors.gold),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: colors.textMain,
                    fontWeight: FontWeight.w900,
                    height: 1.16,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'auto.t_5942a13c56'.tr(),
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textMuted,
                    height: 1.75,
                  ),
                ),
                SizedBox(height: 24.h),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12.r,
                  crossAxisSpacing: 12.r,
                  childAspectRatio: 1.15,
                  children: [
                    _MobileHeroMetric(
                      icon: Icons.star_rounded,
                      value: '93%',
                      label: 'auto.t_a8500d6236'.tr(),
                    ),
                    _MobileHeroMetric(
                      icon: Icons.calendar_month_rounded,
                      value: '+12',
                      label: 'auto.t_07caf2cbc5'.tr(),
                    ),

                    _MobileHeroMetric(
                      icon: Icons.work_rounded,
                      value: '400,000+',
                      label: 'auto.t_12b1d6581c'.tr(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: Duration(milliseconds: 520)).slideY(
          begin: 0.08,
          duration: Duration(milliseconds: 520),
        );
  }
}

class _DesktopAboutHero extends StatelessWidget {
  const _DesktopAboutHero({required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(28.w, 48.h, 28.w, 38.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.bgCard, colors.bgSecondary, colors.bgCard],
        ),
        border: Border.all(color: colors.primaryLight.withValues(alpha: 0.12)),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _HeroDesktopPainter())),
          Column(
            children: [
              _Badge(
                  icon: Icons.groups_rounded, label: 'auto.t_629d28fb52'.tr()),
              SizedBox(height: 20.h),
              Text.rich(
                TextSpan(
                  text: 'auto.t_dccb5014d7'.tr(),
                  children: [
                    TextSpan(
                      text: 'auto.t_2407ba25b1'.tr(),
                      style: TextStyle(color: colors.gold),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: context.textTheme.displaySmall?.copyWith(
                  color: colors.textMain,
                  fontWeight: FontWeight.w900,
                  height: 1.02,
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                'auto.t_5942a13c56'.tr(),
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium?.copyWith(
                  color: colors.textMuted,
                  height: 1.75,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 42.h),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16.r,
                runSpacing: 16.r,
                children: [
                  _DesktopHeroMetric(
                    icon: Icons.work_rounded,
                    value: '400,000+',
                    label: 'auto.t_12b1d6581c'.tr(),
                  ),

                  _DesktopHeroMetric(
                    icon: Icons.calendar_month_rounded,
                    value: '+12',
                    label: 'auto.t_07caf2cbc5'.tr(),
                  ),
                  _DesktopHeroMetric(
                    icon: Icons.star_rounded,
                    value: '93%',
                    label: 'auto.t_a8500d6236'.tr(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DesktopHeroMetric extends StatelessWidget {
  const _DesktopHeroMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Container(
      width: 170.w,
      height: 138.h,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.etbalyColors.bgSubtle,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.primaryLight.withValues(alpha: 0.24)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: colors.gold, size: 25.sp),
          SizedBox(height: 14.h),
          Text(
            value,
            style: context.textTheme.headlineSmall?.copyWith(
              color: colors.textMain,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: colors.textMuted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileHeroMetric extends StatelessWidget {
  const _MobileHeroMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 10.r),
      decoration: BoxDecoration(
        color: context.etbalyColors.bgSubtle,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.primaryLight.withValues(alpha: 0.24)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: colors.gold, size: 22.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: context.textTheme.titleMedium?.copyWith(
              color: colors.textMain,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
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
      final provider = _avatarProvider(members[i].avatar);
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
                      foregroundColor: colors.gold,
                      side: BorderSide(
                          color: colors.gold.withValues(alpha: 0.5)),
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
                    heroTag: viewerIndex.containsKey(i) ? 'team-avatar-$i' : null,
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
                    style: TextStyle(color: colors.gold),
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
            for (final h in profile.highlights) _CheckItem(h.text(isAr), h.color),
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
                color: colors.gold.withValues(alpha: 0.8),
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

    final provider = _avatarProvider(profile.avatar) ?? AssetImage(AppAssets.aboutCeo);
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
          Icon(icon, color: colors.gold, size: 16.sp),
          SizedBox(width: 8.w),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: colors.gold,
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
          TextSpan(text: highlight, style: TextStyle(color: colors.gold)),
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
          Icon(icon, color: colors.gold, size: 15.sp),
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
            color: colors.gold,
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
            Positioned(
              top: 7.h,
              bottom: 7.h,
              right: 7.w,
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
    final bottomPadding = index == 3 ? 0.h : 20.h;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                item.label,
                textAlign: TextAlign.right,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          SizedBox(
            width: 46.w,
            child: Text(
              item.year,
              textAlign: TextAlign.right,
              style: context.textTheme.labelLarge?.copyWith(
                color: colors.gold,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Container(
            width: 16.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: isActive ? dotColor : context.etbalyColors.bgMain,
              shape: BoxShape.circle,
              border: Border.all(color: dotColor, width: 2.5.w),
              boxShadow: [
                BoxShadow(
                  color: dotColor.withValues(alpha: isActive ? 0.48 : 0.18),
                  blurRadius: isActive ? 14 : 8,
                ),
              ],
            ),
          ),
        ],
      ),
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

/// The image to show for a photo stored in the dashboard: the bundled portrait
/// for the default value, a decoded `data:` URI, or the photo on the website.
/// `null` when there is no photo.
ImageProvider? _avatarProvider(String path) {
  final trimmed = path.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed == CeoProfile.defaultAvatar) return AssetImage(AppAssets.aboutCeo);
  if (trimmed.startsWith('data:')) {
    final comma = trimmed.indexOf(',');
    if (comma < 0) return null;
    try {
      return MemoryImage(base64Decode(trimmed.substring(comma + 1)));
    } catch (_) {
      return null;
    }
  }
  return CachedNetworkImageProvider(AboutRepository.assetUrl(trimmed));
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

class _HeroCardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Color(0x11745CBA)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 54) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 54) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final purpleBand = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color(0xFF321069).withValues(alpha: 0.08),
          Color(0xFF321069).withValues(alpha: 0.42),
          Color(0xFF271052).withValues(alpha: 0.68),
        ],
      ).createShader(Offset.zero & size);
    final band = Path()
      ..moveTo(0, size.height * 0.64)
      ..lineTo(size.width * 0.58, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(band, purpleBand);

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          Color(0xFFD4AF37).withValues(alpha: 0.2),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.72),
          radius: 145,
        ),
      );
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.72), 145, glow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroDesktopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Color(0x10745CBA)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 72) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 72) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          Color(0xFFD4AF37).withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.16),
          radius: 250,
        ),
      );
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.16), 250, glow);

    final linePaint = Paint()
      ..color = Color(0x557D5DFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawLine(
      Offset(size.width * 0.04, size.height * 0.1),
      Offset(size.width * 0.18, 0),
      linePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.86, 0),
      Offset(size.width, size.height * 0.15),
      linePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, size.height),
      Offset(size.width, size.height * 0.74),
      linePaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.82),
      Offset(size.width * 0.18, size.height),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AboutBackgroundPainter extends CustomPainter {
  _AboutBackgroundPainter({
    required this.progress,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
  });

  final double progress;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [bgTop, bgMid, bgBottom],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = Color(0x12D4AF37)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 58) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 58) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.5 + math.sin(progress * math.pi * 2) * 18,
        80 + math.cos(progress * math.pi * 2) * 16,
      ),
      radius: 260,
      color: Color(0x20D4AF37),
    );
    _drawOrb(
      canvas,
      center: Offset(size.width + 40, size.height * 0.28),
      radius: 210,
      color: Color(0x1263B3ED),
    );
    _drawOrb(
      canvas,
      center: Offset(-20, size.height * 0.62),
      radius: 190,
      color: Color(0x1068D391),
    );
  }

  void _drawOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AboutBackgroundPainter old) {
    return old.progress != progress || old.bgTop != bgTop;
  }
}
