import 'package:easy_localization/easy_localization.dart';
import 'package:etbaly/src/features/about/presentation/screens/about_screen.dart';
import 'package:etbaly/src/features/careers/presentation/screens/careers_screen.dart';
import 'package:etbaly/src/features/home/presentation/screens/home_page.dart';
import 'package:etbaly/src/features/agency/presentation/screens/services_screen.dart';
import 'package:etbaly/src/features/preparation/presentation/screens/guides_screen.dart';
import 'package:etbaly/src/features/privacy/presentation/screens/privacy_screen.dart';
import 'package:etbaly/src/routing/app_routes.dart';
import 'package:etbaly/src/routing/etbaly_router.dart';
import 'package:etbaly/src/services/storage_service.dart';
import 'package:etbaly/src/services/theme_service.dart';
import 'package:etbaly/src/shared/widgets/etbaly_privacy_link.dart';
import 'package:etbaly/src/shared/app_assets.dart';
import 'package:etbaly/src/shared/widgets/studio_cover.dart';
import 'package:etbaly/src/shared/wrappers/screen_util_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'test_translations.dart';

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
    testWidgets(
        'public navigation and read-only services in ${locale.languageCode}',
        (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final platform = tester.binding.platformDispatcher;
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      platform.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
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
          assetLoader: const TestTranslations(),
          child: ScreenUtilWrapper(
            child: Builder(
              builder: (context) => MaterialApp.router(
                theme: ThemeData(
                    fontFamily: 'Tajawal',
                    brightness: locale.languageCode == 'ar'
                        ? Brightness.dark
                        : Brightness.light),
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
        '/checklist',
        '/planner',
      ]) {
        etbalyRouter.go(oldLink);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(etbalyRouter.routerDelegate.currentConfiguration.uri.path,
            AppRoutes.home,
            reason: oldLink);
        expect(find.byType(HomePage), findsOneWidget);
      }

      final isArabic = locale.languageCode == 'ar';
      final forward = isArabic ? 1.0 : -1.0;
      await tester.dragFrom(const Offset(410, 320), Offset(220 * forward, 0));
      await tester.pumpAndSettle();
      expect(etbalyRouter.routerDelegate.currentConfiguration.uri.path, AppRoutes.guides);
      await tester.dragFrom(const Offset(410, 320), Offset(-220 * forward, 0));
      await tester.pumpAndSettle();
      expect(etbalyRouter.routerDelegate.currentConfiguration.uri.path, AppRoutes.home);
      final brandName = find.text(isArabic ? 'اطْبَعَلِيٌّ' : 'Etba3ly');
      final headerLogo = find.image(const AssetImage(AppAssets.logo));
      for (final homeLink in [brandName, headerLogo]) {
        expect(homeLink, findsOneWidget);
        await tester.tap(find.byIcon(Icons.menu_book_rounded));
        await tester.pumpAndSettle();
        await tester.tap(homeLink);
        await tester.pumpAndSettle();
        expect(etbalyRouter.routerDelegate.currentConfiguration.uri.path,
            AppRoutes.home);
        expect(find.byType(HomePage), findsOneWidget);
      }
      final fireworks = find.byKey(const ValueKey('home-fireworks'));
      final tapHint = find.byKey(const ValueKey('home-logo-pointer'));
      final introAnimations = find.descendant(
          of: find.byType(StudioCover), matching: find.byType(Animate));
      platform.clearAccessibilityFeaturesTestValue();
      await tester.pumpAndSettle();
      expect(introAnimations, findsNWidgets(3));
      final pulse = find.byKey(const ValueKey('home-logo-pulse'));
      platform.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pumpAndSettle();
      expect(pulse, findsNothing);
      expect(introAnimations, findsNothing);
      final sheen = find.byKey(const ValueKey('hero-title-sheen'));
      final arrow = find.byKey(const ValueKey('hero-cta-arrow'));
      expect(sheen, findsNothing);
      expect(arrow, findsNothing);
      expect(tapHint, findsOneWidget);
      platform.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final startDiameter = tester.getSize(pulse).width;
      final pointerStart = tester.getCenter(tapHint);
      await tester.pump(const Duration(milliseconds: 450));
      expect(sheen, findsOneWidget);
      expect(tester.getSize(pulse).width, greaterThan(startDiameter));
      expect(tester.getCenter(tapHint).dx, lessThan(pointerStart.dx));
      await tester.pump(const Duration(milliseconds: 760));
      final arrowPosition =
          tester.widget<Transform>(arrow).transform.getTranslation().x;
      expect(isArabic ? -arrowPosition : arrowPosition, greaterThan(4));
      await tester.pump(const Duration(milliseconds: 2790));
      await tester.pump(const Duration(milliseconds: 500));
      expect(sheen, findsOneWidget);
      await tester.pumpAndSettle();
      expect(pulse, findsNothing);
      expect(tapHint, findsOneWidget);
      await tester.tap(find.byTooltip(isArabic
          ? 'اضغط على شعار اطبعلي لعرض الألعاب النارية'
          : 'Tap the Etba3ly logo for fireworks'));
      await tester.pump();
      expect(fireworks, findsOneWidget);
      expect(tapHint, findsNothing);
      await tester.pumpAndSettle();
      expect(fireworks, findsNothing);
      final code = find.text(isArabic ? 'EN' : 'AR');
      expect(tester.getCenter(find.byIcon(Icons.language)).dx,
          lessThan(tester.getCenter(code).dx));
      await tester.tap(code);
      await tester.pumpAndSettle();
      final other = find.text(isArabic ? 'AR' : 'EN');
      expect(tester.getCenter(find.byIcon(Icons.language)).dx,
          lessThan(tester.getCenter(other).dx));
      expect(tester.widget<Text>(other).style?.fontFamily, 'Sora');
      await tester.tap(other);
      await tester.pumpAndSettle();
      final design =
          find.text(isArabic ? 'التصميم والهوية' : 'Design & identity');
      await tester.ensureVisible(design);
      await tester.tap(design);
      await tester.pumpAndSettle();
      expect(find.byType(ServicesScreen), findsOneWidget);
      expect(find.text(isArabic ? 'أمثلة من الشغل' : 'Examples of the work'),
          findsOneWidget);
      expect(find.byType(EditableText), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final tall = find.widgetWithText(ChoiceChip, isArabic ? 'رأسي' : 'Tall');
      await tester.ensureVisible(tall);
      expect(find.text('1920 × 1080'), findsOneWidget);
      await tester.tap(tall);
      await tester.pumpAndSettle();
      expect(find.text('1080 × 1920'), findsOneWidget);
      final edge = find.byTooltip(isArabic ? 'الضلع الأقصر' : 'Short edge');
      await tester.ensureVisible(edge);
      await tester.tap(edge);
      await tester.pumpAndSettle();
      await tester.tap(find.text('720 px'));
      await tester.pumpAndSettle();
      expect(find.text('720 × 1280'), findsOneWidget);
      final square =
          find.widgetWithText(ChoiceChip, isArabic ? 'مربّع' : 'Square');
      await Scrollable.ensureVisible(tester.element(square), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(square);
      await tester.pumpAndSettle();
      expect(find.text('720 × 720'), findsOneWidget);
      String? copiedSize;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedSize = call.arguments['text'] as String;
        }
        return null;
      });
      addTearDown(() =>
          messenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final copySize = find.text(isArabic ? 'انسخ المقاس' : 'Copy size');
      await Scrollable.ensureVisible(tester.element(copySize), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(copySize);
      await tester.pumpAndSettle();
      expect(copiedSize, '720 × 720 px');
      expect(find.text(isArabic ? 'تم نسخ المقاس' : 'Size copied'),
          findsOneWidget);
      final list = tester.state<ScrollableState>(find
          .descendant(
              of: find.byType(HomePage), matching: find.byType(Scrollable))
          .first);
      expect(list.position.pixels, greaterThan(0));
      await tester.tap(brandName);
      await tester.pumpAndSettle();
      expect(list.position.pixels, 0);
      final event =
          find.widgetWithText(ChoiceChip, isArabic ? 'فعالية' : 'An event');
      await tester.ensureVisible(event);
      await tester.tap(event);
      await tester.pumpAndSettle();
      expect(
          find.text(isArabic ? 'اعمل دعوة واضحة' : 'Make a clear invitation'),
          findsOneWidget);
      await tester.tap(find.byIcon(Icons.menu_book_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(GuidesScreen), findsOneWidget);
      expect(find.byTooltip(isArabic ? 'تواصل مع اطبعلي' : 'Contact Etba3ly'),
          findsOneWidget);
      await tester.tap(find.text(isArabic ? 'خلفية فاتحة' : 'Dark background'));
      await tester.pumpAndSettle();
      final selector = find.byType(SegmentedButton<bool>);
      expect(
          tester.widget<SegmentedButton<bool>>(selector).selected, {!isArabic});
      await tester
          .tap(find.text(isArabic ? 'خلفية داكنة' : 'Light background'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.zoom_out_map_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
          find.text(isArabic
              ? 'إعلان اطبعلي على خلفية داكنة'
              : 'Etba3ly hiring poster on a light background'),
          findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-600, 0), 1500);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(
          find.text(isArabic
              ? 'إعلان اطبعلي على خلفية فاتحة'
              : 'Etba3ly hiring poster on a dark background'),
          findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(
          find.text(isArabic ? 'اقرأ بريف التصميم' : 'Read a design brief'));
      await tester.pumpAndSettle();
      expect(find.textContaining(isArabic ? 'مكتبة بتنظّم' : 'A library wants'),
          findsOneWidget);

      await tester.tap(find.byIcon(Icons.widgets_outlined).last);
      await tester.pumpAndSettle();
      expect(find.byType(ServicesScreen), findsOneWidget);
      final webService = find.widgetWithText(
          ChoiceChip, isArabic ? 'تصميم المواقع' : 'Web design');
      await tester.tap(webService);
      await tester.pumpAndSettle();
      expect(find.text(isArabic ? 'قبل التسليم' : 'Before handoff'),
          findsOneWidget);
      expect(find.byTooltip(isArabic ? 'مقر اطبعلي' : 'Etba3ly office'),
          findsOneWidget);
      expect(
          find.textContaining(
              isArabic ? 'في موقع تعريفي لشركة' : 'A company profile site'),
          findsOneWidget);
      expect(find.byType(EditableText), findsNothing);

      final wireframe =
          find.text(isArabic ? 'الرسم التخطيطي للصفحة' : 'Wireframe');
      await tester.ensureVisible(wireframe);
      await tester.tap(wireframe);
      await tester.pumpAndSettle();
      final meaning =
          find.textContaining(isArabic ? 'رسم بسيط لترتيب' : 'A simple layout');
      expect(meaning, findsOneWidget);
      await tester.tap(wireframe);
      await tester.pumpAndSettle();
      expect(meaning, findsNothing);
      await tester.tap(find.byIcon(Icons.people));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(AboutScreen), findsOneWidget);
      final video =
          find.widgetWithText(ChoiceChip, isArabic ? 'الفيديو' : 'Video');
      await tester.ensureVisible(video);
      await tester.tap(video);
      await tester.pump();
      expect(
          find.text(
              isArabic ? 'نحوّل النص للقطات' : 'Turn a script into shots'),
          findsOneWidget);
      await tester.tap(find.byIcon(Icons.work_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CareersScreen), findsOneWidget);
      final policyLink = find.byType(EtbalyPrivacyLink);
      await tester.scrollUntilVisible(
        policyLink,
        600,
        scrollable: find
            .descendant(
              of: find.byType(CareersScreen),
              matching: find.byType(Scrollable),
            )
            .first,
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
