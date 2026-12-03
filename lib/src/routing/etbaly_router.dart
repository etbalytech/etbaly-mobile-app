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
import '../shared/etbaly_web_tokens.dart';

import '../features/home/presentation/screens/home_page.dart';
import '../features/about/presentation/screens/about_screen.dart';
import '../features/careers/presentation/screens/careers_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom Navigation Bar for Etbaly App
class EtbalyNavBar extends StatefulWidget {
  const EtbalyNavBar({super.key, required this.child});

  final Widget child;

  @override
  State<EtbalyNavBar> createState() => _EtbalyNavBarState();
}

class _EtbalyNavBarState extends State<EtbalyNavBar> {
  static const _mainRoutes = [
    AppRoutes.home,
    AppRoutes.about,
    AppRoutes.careers,
  ];

  void _onNavigationSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 200) return;
    final location = GoRouterState.of(context).uri.path;
    // Only switch between the main pages; never abandon a nested form or gallery.
    final index = _mainRoutes.indexOf(location);
    if (index < 0) return;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final forward = isRtl ? velocity > 0 : velocity < 0;
    final next = index + (forward ? 1 : -1);
    if (next >= 0 && next < _mainRoutes.length) context.go(_mainRoutes[next]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: const _EtbalyBrandAppBar(),
      body: widget.child,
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
          child: GestureDetector(
            onHorizontalDragEnd: _onNavigationSwipe,
            behavior: HitTestBehavior.translucent,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      context,
                      icon: Icons.home,
                      label: 'navigation.home'.tr(),
                      route: AppRoutes.home,
                      isActive: location == AppRoutes.home,
                    ),
                    _buildNavItem(
                      context,
                      icon: Icons.people,
                      label: 'navigation.about'.tr(),
                      route: AppRoutes.about,
                      isActive: location == AppRoutes.about,
                    ),
                    _buildNavItem(
                      context,
                      icon: Icons.work_outline_rounded,
                      label: 'navigation.careers'.tr(),
                      route: AppRoutes.careers,
                      isActive: location == AppRoutes.careers,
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
                    child: Icon(icon,
                        size: 20.sp,
                        color: isActive
                            ? etbalyColors.primary
                            : etbalyColors.textLight),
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
                        color: isActive
                            ? etbalyColors.primary
                            : etbalyColors.textLight,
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
  const _EtbalyBrandAppBar();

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
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 10.h),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: context.locale.languageCode == 'ar'
                    ? 'العودة إلى الرئيسية'
                    : 'Go to home',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16.r),
                    onTap: () => context.go(AppRoutes.home),
                    child: const _AppBarBrand(),
                  ),
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _ThemeToggleButton(),
                  SizedBox(width: 10.w),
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
          width: 46.w,
          height: 46.h,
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
        SizedBox(width: 10.w),
        Text(
          'auto.t_135dd3f6f1'.tr(),
          style: context.textTheme.headlineSmall?.copyWith(
            color: context.etbalyColors.textMain,
            fontSize: 24.sp,
            fontWeight: FontWeight.w900,
            height: 0.95,
          ),
        ),
      ],
    );
  }
}

class _AppBarLanguageButton extends StatelessWidget {
  const _AppBarLanguageButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = context.locale.languageCode == 'ar' ? 'EN' : 'AR';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999.r),
        child: Container(
          height: 44.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: context.etbalyColors.badgeBg,
            borderRadius: BorderRadius.circular(999.r),
            border: Border.all(color: context.etbalyColors.borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.etbalyColors.textMuted,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(width: 10.w),
              Icon(
                Icons.language,
                color: context.etbalyColors.textMuted,
                size: 22.sp,
              ),
            ],
          ),
        ),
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
          builder: (context, state) => const HomePage(),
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
