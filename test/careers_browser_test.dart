import 'package:easy_localization/easy_localization.dart';
import 'package:etbaly/src/features/careers/presentation/screens/careers_screen.dart';
import 'package:etbaly/src/shared/wrappers/screen_util_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _Browser extends UrlLauncherPlatform {
  @override
  LinkDelegate? get linkDelegate => null;

  final calls = <(String, PreferredLaunchMode)>[];
  bool available = true;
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
        child: ScreenUtilWrapper(
            child: Builder(
                builder: (context) => MaterialApp(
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
