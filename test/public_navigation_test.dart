import 'package:easy_localization/easy_localization.dart';
import 'package:etbaly/src/features/about/presentation/screens/about_screen.dart';
import 'package:etbaly/src/features/careers/presentation/screens/careers_screen.dart';
import 'package:etbaly/src/features/home/presentation/screens/home_page.dart';
import 'package:etbaly/src/features/privacy/presentation/screens/privacy_screen.dart';
import 'package:etbaly/src/routing/app_routes.dart';
import 'package:etbaly/src/routing/etbaly_router.dart';
import 'package:etbaly/src/services/storage_service.dart';
import 'package:etbaly/src/services/theme_service.dart';
import 'package:etbaly/src/shared/widgets/etbaly_privacy_link.dart';
import 'package:etbaly/src/shared/wrappers/screen_util_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'start_now_draft': 'draft',
      'services_catalog_v1': 'cached catalogue',
      'contact_last_submit': 1,
      'portfolio_review_last_submit': 1,
      'etbaly_theme_mode': 'light',
    });
    await EasyLocalization.ensureInitialized();
    await StorageService.instance.init();
    await ThemeService.instance.init();
    final font = FontLoader('Tajawal')
      ..addFont(rootBundle.load('assets/fonts/tajwal/Tajawal-Regular.ttf'));
    await font.load();
  });

  test('upgrading discards old commercial data and keeps the theme', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'etbaly_theme_mode'});
    expect(prefs.getString('etbaly_theme_mode'), 'light');
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets('old links and hiring navigation in ${locale.languageCode}',
        (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(1640, 2360);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          startLocale: locale,
          saveLocale: false,
          path: 'assets/translations',
          child: ScreenUtilWrapper(
            child: Builder(
              builder: (context) => MaterialApp.router(
                theme: ThemeData(fontFamily: 'Tajawal'),
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                routerConfig: etbalyRouter,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      for (final oldLink in [
        '/services',
        '/services/boost',
        '/expertises/facebook-pages',
        '/expertises/instagram-accounts',
        '/expertises/advertising-campaigns',
        '/why-choose-us/results',
        '/contact?package=social',
        '/start-now?service=content',
        '/payments',
      ]) {
        etbalyRouter.go(oldLink);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(etbalyRouter.routerDelegate.currentConfiguration.uri.path,
            AppRoutes.home,
            reason: oldLink);
        expect(find.byType(HomePage), findsOneWidget);
      }

      await tester.tap(find.byIcon(Icons.people));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(AboutScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.work_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CareersScreen), findsOneWidget);
      final policyLink = find.byType(EtbalyPrivacyLink);
      await tester.scrollUntilVisible(
        policyLink,
        600,
        scrollable: find.descendant(
          of: find.byType(CareersScreen),
          matching: find.byType(Scrollable),
        ).first,
      );
      await Scrollable.ensureVisible(tester.element(policyLink),
          alignment: 0.5);
      await tester.pump();
      await tester.tap(policyLink);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PrivacyScreen), findsOneWidget);
      expect(
          find.text(locale.languageCode == 'ar'
              ? 'سياسة الخصوصية'
              : 'Privacy Policy'),
          findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CareersScreen), findsOneWidget);
      etbalyRouter.go(AppRoutes.home);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
