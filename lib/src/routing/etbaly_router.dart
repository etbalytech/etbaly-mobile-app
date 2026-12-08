import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../features/privacy/presentation/screens/privacy_screen.dart';
import 'app_routes.dart';
import 'global_navigator.dart';
import '../extensions/context_extension.dart';
import '../services/theme_service.dart';
import '../shared/app_assets.dart';
import '../shared/widgets/whatsapp_contact.dart';
import '../shared/widgets/office_location.dart';
import '../shared/etbaly_web_tokens.dart';

import '../features/home/presentation/screens/home_page.dart';
import '../features/about/presentation/screens/about_screen.dart';
import '../features/careers/presentation/screens/careers_screen.dart';
import '../features/agency/presentation/screens/services_screen.dart';
import '../features/preparation/presentation/screens/guides_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom Navigation Bar for Etbaly App
class EtbalyNavBar extends StatefulWidget {
  const EtbalyNavBar({super.key, required this.child});

  final Widget child;

  @override
  State<EtbalyNavBar> createState() => _EtbalyNavBarState();
}

class _EtbalyNavBarState extends State<EtbalyNavBar> {
  final _homeScroll = ScrollController();

  @override
  void dispose() {
    _homeScroll.dispose();
    super.dispose();
  }

  void _openHome() {
    if (GoRouterState.of(context).uri.path != AppRoutes.home ||
        !_homeScroll.hasClients) {
      context.go(AppRoutes.home);
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _homeScroll.jumpTo(0);
    } else {
      _homeScroll.animateTo(0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic);
    }
  }

  static const _mainRoutes = [
    (AppRoutes.home, 'navigation.home', Icons.home),
    (AppRoutes.guides, 'navigation.guides', Icons.menu_book_rounded),
    (AppRoutes.services, 'navigation.services', Icons.widgets_outlined),
    (AppRoutes.about, 'navigation.about', Icons.people),
    (AppRoutes.careers, 'navigation.careers', Icons.work_outline_rounded),
  ];

  double _drag = 0;
  bool _dragging = false;

  Widget _swipeSurface(Widget child, {bool follow = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) { _drag = 0; },
      onHorizontalDragUpdate: (details) {
        _drag += details.primaryDelta ?? 0;
        if (follow && !MediaQuery.disableAnimationsOf(context)) setState(() => _dragging = true);
      },
      onHorizontalDragCancel: _resetSwipe,
      onHorizontalDragEnd: _onNavigationSwipe,
      child: follow ? AnimatedSlide(
        offset: Offset(_dragging ? (_drag / MediaQuery.sizeOf(context).width).clamp(-.25,.25).toDouble() : 0, 0),
        duration: _dragging || MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: child,
      ) : child,
    );
  }

  void _resetSwipe() {
    if (_dragging) setState(() => _dragging = false);
    _drag = 0;
  }

  void _onNavigationSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final distance = _drag;
    _resetSwipe();
    final fling = velocity.abs() >= 420 && distance.abs() >= 16;
    if (!fling && distance.abs() < (MediaQuery.sizeOf(context).width * .16).clamp(48, 100)) return;
    final direction = fling ? velocity : distance;
    final location = GoRouterState.of(context).uri.path;
    // Only switch between the main pages; never abandon a nested form or gallery.
    final index = _mainRoutes.indexWhere((item) => item.$1 == location);
    if (index < 0) return;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final forward = isRtl ? direction > 0 : direction < 0;
    final next = index + (forward ? 1 : -1);
    if (next >= 0 && next < _mainRoutes.length) {
      context.go(_mainRoutes[next].$1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: _EtbalyBrandAppBar(onHome: _openHome),
      body: _swipeSurface(widget.child, follow: true),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    final etbalyColors = context.etbalyColors;
    final location = GoRouterState.of(context).uri.path;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: etbalyColors.bgCard.withValues(alpha: 0.88),
            border: Border(
              top: BorderSide(
                color: etbalyColors.borderColor.withValues(alpha: 0.3),
                width: 1.w,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: etbalyColors.cardShadow,
                blurRadius: 20.r,
                offset: Offset(0.w, -4.h),
                spreadRadius: 0.r,
              ),
            ],
          ),
          child: _swipeSurface(
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (final (route, label, icon) in _mainRoutes)
                      _buildNavItem(
                        context,
                        icon: icon,
                        label: context.tr(label),
                        route: route,
                        isActive: location == route,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String route,
    required bool isActive,
  }) {
    final etbalyColors = context.etbalyColors;

    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final ink = isActive
        ? (context.isDarkMode
            ? etbalyColors.primaryLight
            : etbalyColors.primaryDark)
        : etbalyColors.textMuted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isActive ? null : () => context.go(route),
            borderRadius: BorderRadius.circular(12.r),
            child: AnimatedContainer(
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 3.w),
              decoration: BoxDecoration(
                color: isActive
                    ? etbalyColors.primary.withValues(alpha: 0.10)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: isActive ? 1.08 : 1,
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    child: Icon(icon, size: 20.sp, color: ink),
                  ),
                  SizedBox(height: 4.h),
                  // Longer labels ("مجالات خبرتنا") shrink a little instead of
                  // being cut off.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: ink,
                        fontSize: 10.sp,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EtbalyBrandAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _EtbalyBrandAppBar({required this.onHome});
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.etbalyColors.bgMain,
        border: Border(
          bottom: BorderSide(color: context.etbalyColors.borderSubtle),
        ),
        boxShadow: [
          BoxShadow(
            color: context.etbalyColors.cardShadow,
            blurRadius: 18.r,
            offset: Offset(0.w, 8.h),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width < 400 ? 8 : 16.w)
              .copyWith(top: 8.h, bottom: 10.h),
          child: Row(
            children: [
              Expanded(
                  child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                    button: true,
                    label:
                        "${context.tr('auto.t_135dd3f6f1')} – ${context.tr('navigation.home')}",
                    onTap: onHome,
                    excludeSemantics: true,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16.r),
                        onTap: onHome,
                        child: const _AppBarBrand(),
                      ),
                    )),
              )),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const OfficeLocationButton(),
                  const WhatsAppContact(),
                  const _ThemeToggleButton(),
                  const SizedBox(width: 4),
                  _AppBarLanguageButton(
                    onTap: () {
                      final nextLocale = context.locale.languageCode == 'ar'
                          ? const Locale('en')
                          : const Locale('ar');
                      context.setLocale(nextLocale);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(74);
}

class _AppBarBrand extends StatelessWidget {
  const _AppBarBrand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: const Color(0x44D4AF37), blurRadius: 14.r),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(AppAssets.logo, fit: BoxFit.contain),
        ),
        const SizedBox(width: 8),
        Flexible(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.tr('auto.t_135dd3f6f1'),
                  maxLines: 1,
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: context.etbalyColors.textMain,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ))),
      ],
    );
  }
}

class _AppBarLanguageButton extends StatelessWidget {
  const _AppBarLanguageButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final arabic = context.locale.languageCode == 'ar';
    final colors = context.etbalyColors;
    return Tooltip(
      message: arabic ? 'التبديل إلى الإنجليزية' : 'Switch to Arabic',
      child: Material(
        color: colors.badgeBg,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(side: BorderSide(color: colors.borderColor)),
        child: InkWell(
            onTap: onTap,
            child: SizedBox(
                width: MediaQuery.sizeOf(context).width < 400 ? 64 : 78,
                height: 44,
                child: Row(
                    textDirection: TextDirection.ltr,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.language, color: colors.textMuted, size: 20),
                      const SizedBox(width: 6),
                      Text(arabic ? 'EN' : 'AR',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              color: colors.textMuted)),
                    ]))),
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.instance.themeMode,
      builder: (context, themeMode, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isAr = context.locale.languageCode == 'ar';
        return Tooltip(
          message: isDark
              ? (isAr ? 'تفعيل الوضع النهاري' : 'Switch to light mode')
              : (isAr ? 'تفعيل الوضع الليلي' : 'Switch to dark mode'),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: ThemeService.instance.toggle,
              borderRadius: BorderRadius.circular(999.r),
              child: Container(
                width: 44.w,
                height: 44.h,
                decoration: BoxDecoration(
                  color: context.etbalyColors.badgeBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.etbalyColors.borderColor),
                ),
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  child: Icon(
                    isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round,
                    key: ValueKey(isDark),
                    color: isDark
                        ? EtbalyWebColors.gold
                        : context.etbalyColors.primary,
                    size: 22.sp,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Etbaly App Router Configuration
final GoRouter etbalyRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.home,
  onException: (context, state, router) => router.go(AppRoutes.home),
  routes: [
    // Shell route with bottom navigation
    ShellRoute(
      builder: (context, state, child) => EtbalyNavBar(child: child),
      routes: [
        // Main navigation routes
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          builder: (context, state) => HomePage(
              scrollController: context
                  .findAncestorStateOfType<_EtbalyNavBarState>()
                  ?._homeScroll),
        ),
        GoRoute(
          path: AppRoutes.guides,
          name: 'guides',
          builder: (context, state) => const GuidesScreen(),
        ),
        GoRoute(
          path: AppRoutes.services,
          name: 'agencyServices',
          builder: (context, state) => ServicesScreen(
              key: ValueKey(state.uri.queryParameters['service']),
              initialService: state.uri.queryParameters['service']),
        ),
        GoRoute(
          path: AppRoutes.about,
          name: 'about',
          builder: (context, state) => const AboutScreen(),
        ),
        GoRoute(
          path: AppRoutes.careers,
          name: 'careers',
          builder: (context, state) => const CareersScreen(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.privacy,
      name: 'privacy',
      builder: (context, state) => const PrivacyScreen(),
    ),
  ],
);
