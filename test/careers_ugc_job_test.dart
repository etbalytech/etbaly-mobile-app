import 'package:easy_localization/easy_localization.dart';
import 'package:etbaly/src/features/careers/presentation/screens/careers_screen.dart';
import 'package:etbaly/src/shared/wrappers/screen_util_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FormTestTranslations extends AssetLoader {
  const _FormTestTranslations();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async => {};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final font = FontLoader('Tajawal')
      ..addFont(rootBundle.load('assets/fonts/tajwal/Tajawal-Regular.ttf'));
    await font.load();
  });

  testWidgets(
      'UGC applicants get the public hiring form without the trainee checklist',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        startLocale: const Locale('ar'),
        path: 'assets/translations',
        assetLoader: const _FormTestTranslations(),
        child: ScreenUtilWrapper(
          child: Builder(
              builder: (context) => MaterialApp(
                    locale: context.locale,
                    theme: ThemeData(fontFamily: 'Tajawal'),
                    supportedLocales: context.supportedLocales,
                    localizationsDelegates: context.localizationDelegates,
                    home: const CareersScreen(),
                  )),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final picker = find.text('اختر الوظيفة المتقدم إليها');
    await Scrollable.ensureVisible(tester.element(picker), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(picker));
    await tester.pumpAndSettle();
    final job = find.text('UGC Creator & Editor').last;
    await tester.ensureVisible(job);
    await tester.pumpAndSettle();
    await tester.tap(job);
    await tester.pumpAndSettle();

    expect(find.text('تصميم جرافيك الحملة'), findsOneWidget);
    expect(find.text('Skills'), findsOneWidget);
    expect(find.text('Experience'), findsOneWidget);
    expect(find.textContaining('٥٠ سؤال'), findsNothing);
    expect(find.text('تصوير المنتج وصناعة محتوى UGC'), findsNothing);
    expect(find.byType(CheckboxListTile), findsNothing);
  });
}
