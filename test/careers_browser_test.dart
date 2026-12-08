import 'package:easy_localization/easy_localization.dart';
import 'package:etbaly/src/features/careers/presentation/screens/careers_screen.dart';
import 'package:etbaly/src/shared/wrappers/screen_util_wrapper.dart';
import 'package:etbaly/src/shared/widgets/whatsapp_contact.dart';
import 'package:etbaly/src/shared/widgets/office_location.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:etbaly/src/theme/theme.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'test_translations.dart';

class _Browser extends UrlLauncherPlatform {
  @override
  LinkDelegate? get linkDelegate => null;

  final calls = <(String, PreferredLaunchMode)>[];
  final installedSchemes = <String>{};
  bool available = true;
  @override
  Future<bool> canLaunch(String url) async =>
      installedSchemes.contains(Uri.parse(url).scheme);
  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    calls.add((url, options.mode));
    return available;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final ar in [true, false]) {
    testWidgets('WhatsApp and office map links and copy actions (Arabic: $ar)',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final original = UrlLauncherPlatform.instance;
      final browser = _Browser();
      UrlLauncherPlatform.instance = browser;
      addTearDown(() => UrlLauncherPlatform.instance = original);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      });
      addTearDown(() =>
          messenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await tester.pumpWidget(EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        startLocale: Locale(ar ? 'ar' : 'en'),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const TestTranslations(),
        child: Builder(
            builder: (context) => MaterialApp(
                  theme: ThemeData(
                      platform:
                          ar ? TargetPlatform.iOS : TargetPlatform.android,
                      brightness: ar ? Brightness.dark : Brightness.light),
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: context.localizationDelegates,
                  home: const Scaffold(
                      body: Row(children: [
                    WhatsAppContact(),
                    OfficeLocationButton()
                  ])),
                )),
      ));
      await tester.pumpAndSettle();
      await tester
          .tap(find.byTooltip(ar ? 'تواصل مع اطبعلي' : 'Contact Etba3ly'));
      await tester.pumpAndSettle();
      expect(find.text('01010285020'), findsOneWidget);
      expect(browser.calls, isEmpty);
      final open = find.text(ar ? 'فتح واتساب' : 'Open WhatsApp');
      if (ar) {
        for (final scheme in ['whatsapp-smb', 'whatsapp-consumer']) {
          browser.installedSchemes.add(scheme);
          await tester.tap(open);
          await tester.pumpAndSettle();
          expect(browser.calls.single, (
            '$scheme://send?phone=201010285020',
            PreferredLaunchMode.externalApplication
          ));
          browser.installedSchemes.clear();
          browser.calls.clear();
        }
        browser.installedSchemes.addAll(['whatsapp-consumer', 'whatsapp-smb']);
        await tester.tap(open);
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(browser.calls, isEmpty);
        await tester.tap(open);
        await tester.pumpAndSettle();
        await tester.tap(find.text('واتساب للأعمال'));
        await tester.pumpAndSettle();
        expect(
            browser.calls.single.$1, 'whatsapp-smb://send?phone=201010285020');
        browser.installedSchemes.clear();
        browser.calls.clear();
      } else {
        const android = MethodChannel('com.etba3lydm.app/whatsapp');
        bool foundClient = true;
        int requests = 0;
        messenger.setMockMethodCallHandler(android, (call) async {
          expect(call.method, 'openChat');
          expect(call.arguments['phone'], '201010285020');
          requests++;
          return foundClient;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(android, null));
        await tester.tap(open);
        await tester.pumpAndSettle();
        expect(requests, 1);
        expect(browser.calls, isEmpty);
        foundClient = false;
      }
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(browser.calls, [
        ('https://wa.me/201010285020', PreferredLaunchMode.externalApplication)
      ]);
      browser.available = false;
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(
          find.textContaining(
              ar ? 'تعذّر فتح واتساب' : 'Couldn’t open WhatsApp'),
          findsOneWidget);
      await tester.tap(find.byTooltip(ar ? 'نسخ الرقم' : 'Copy number'));
      await tester.pumpAndSettle();
      expect(copied, '01010285020');
      expect(find.text(ar ? 'تم نسخ الرقم' : 'Number copied'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      browser.calls.clear();
      browser.available = true;
      await tester.tap(find.byTooltip(ar ? 'مقر اطبعلي' : 'Etba3ly office'));
      await tester.pumpAndSettle();
      expect(browser.calls, isEmpty);
      final address = ar
          ? 'أبو يوسف الرئيسي، العجمي، الإسكندرية، مصر'
          : 'Abu Youssef Main Road, Al Agamy, Alexandria, Egypt';
      expect(find.text(address), findsOneWidget);
      final maps = find.text(ar ? 'فتح في خرائط Apple' : 'Open in Google Maps');
      await tester.tap(maps);
      await tester.pumpAndSettle();
      expect(browser.calls.single, (
        ar
            ? 'https://maps.apple.com/place?coordinate=31.0947248,29.7536868&name=Etba3ly'
            : 'https://maps.app.goo.gl/kHdWiv47KVqSdRgd8',
        PreferredLaunchMode.externalApplication
      ));
      browser.available = false;
      await tester.tap(maps);
      await tester.pumpAndSettle();
      expect(
          find.textContaining(ar ? 'تعذّر فتح الخرائط' : 'Couldn’t open Maps'),
          findsOneWidget);
      await tester.tap(find.text(ar ? 'نسخ العنوان' : 'Copy address'));
      await tester.pumpAndSettle();
      expect(copied, startsWith(address));
      expect(
          find.text(ar ? 'تم نسخ العنوان' : 'Address copied'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
    testWidgets('Browse roles and apply in an external browser (Arabic: $ar)',
        (tester) async {
      final original = UrlLauncherPlatform.instance;
      final browser = _Browser();
      UrlLauncherPlatform.instance = browser;
      addTearDown(() => UrlLauncherPlatform.instance = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        startLocale: Locale(ar ? 'ar' : 'en'),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const TestTranslations(),
        child: ScreenUtilWrapper(
            child: Builder(
                builder: (context) => MaterialApp(
                      theme: ar
                          ? buildLightTheme(locale: context.locale)
                          : buildDarkTheme(locale: context.locale),
                      locale: context.locale,
                      supportedLocales: context.supportedLocales,
                      localizationsDelegates: context.localizationDelegates,
                      home: const Scaffold(body: CareersScreen()),
                    ))),
      ));
      await tester.pumpAndSettle();
      final apply = find.text(ar ? 'قدّم على وظيفة' : 'Apply for a job');
      final workplace =
          ar ? 'من مقر الشركة في الإسكندرية' : 'On-site in Alexandria';
      expect(find.text(workplace), findsWidgets);
      expect(find.text(ar ? 'ريموت' : 'Remote'), findsNothing);
      expect(find.byType(EditableText), findsNothing);
      final tech = find.widgetWithText(ChoiceChip, ar ? 'تقنية' : 'Tech');
      void expectLegible(Color surface) {
        final text = tester.widget<RichText>(
            find.descendant(of: tech, matching: find.byType(RichText)).first);
        final ink = text.text.style!.color!.computeLuminance();
        final bg = surface.computeLuminance();
        final contrast =
            ink > bg ? (ink + .05) / (bg + .05) : (bg + .05) / (ink + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }

      final services = find.text(ar ? 'خدماتنا' : 'Our services');
      await tester.ensureVisible(services);
      await tester.tap(services);
      await tester.pumpAndSettle();
      expect(find.text(ar ? 'تصوير وإنتاج الريلز' : 'Reels and short films'), findsOneWidget);
      await tester.tap(services);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(tech.hitTestable(), 180);
      await Scrollable.ensureVisible(tester.element(tech), alignment: .45);
      await tester.pumpAndSettle();
      final palette = ChipTheme.of(tester.element(tech));
      expectLegible(palette.backgroundColor!);
      await tester.tap(tech);
      await tester.pumpAndSettle();
      expectLegible(palette.secondarySelectedColor!);
      expect(find.text('Web Developer'), findsOneWidget);
      expect(find.text('CEO'), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, ar ? 'الكل' : 'All'));
      await tester.pumpAndSettle();
      expect(find.text('CEO'), findsOneWidget);
      await tester.ensureVisible(apply);
      await tester.tap(apply);
      await tester.pumpAndSettle();
      final job = find.text('UGC Creator & Editor');
      await tester.scrollUntilVisible(job, 260);
      await Scrollable.ensureVisible(tester.element(job), alignment: .4);
      await tester.pumpAndSettle();
      await tester.tap(job);
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(BottomSheet), matching: job),
          findsOneWidget);
      expect(find.text(ar ? 'تصميم جرافيك الحملة' : 'Design campaign graphics'),
          findsOneWidget);
      expect(find.text(ar ? 'المهارات المطلوبة' : 'Required skills'),
          findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(BottomSheet), matching: find.text(workplace)),
          findsOneWidget);
      await tester.tap(apply.last);
      await tester.pumpAndSettle();
      expect(
          browser.calls,
          List.filled(2, (
            'https://etba3ly-dm.com/careers',
            PreferredLaunchMode.externalApplication
          )));
      browser.available = false;
      await tester.tap(apply.last);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
