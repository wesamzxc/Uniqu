import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/core/app_routes.dart';
import 'package:uniqu/core/appearance.dart';
import 'package:uniqu/main.dart';
import 'package:uniqu/models/market_listing.dart';
import 'package:uniqu/screens/home_page.dart';
import 'package:uniqu/screens/listing_details.dart';

import 'support/test_backend.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'Seller card matches other cards and uses LTR numbers, dark=$dark',
      (t) async {
        await t.pumpWidget(
          MaterialApp(
            theme: appTheme(dark),
            home: const ListingDetails(
              listing: MarketListing(
                'حاسبة',
                '60 ريال',
                'العابدية',
                'الأجهزة',
                Icons.calculate,
                sellerPhone: '0549981224',
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        BoxDecoration card(String label) =>
            t
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.text(label),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration;
        expect(card('رقم البائع'), card('البائع'));
        expect(card('رقم البائع'), card('موقع الاستلام'));
        final number = t.widget<Text>(find.text('054 998 1224'));
        expect(number.textDirection, TextDirection.ltr);
        final price =
            t.widget<Text>(find.text('60 ريال')).textSpan! as TextSpan;
        final digits = price.children!.first as TextSpan;
        expect(digits.text, '60');
        expect(
          digits.style!.color,
          dark ? Colors.white : const Color(0xFF102719),
        );
        final currency = price.children!.last as TextSpan;
        expect(currency.style!.color, digits.style!.color);
        for (final style in [number.style!, digits.style!]) {
          expect(
            style.fontFeatures,
            contains(const FontFeature.tabularFigures()),
          );
        }
        final copy = t.widget<TextButton>(
          find.byWidgetPredicate((widget) => widget is TextButton),
        );
        expect(
          copy.style!.backgroundColor!.resolve({}),
          const Color(0xFF95B88B),
        );
      },
    );
  }

  Future<NavigatorState> openMarket(WidgetTester tester) async {
    await tester.pumpWidget(MainApp(backend: TestBackend(showSamples: true)));
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushNamedAndRemoveUntil(marketRoute, (_) => false);
    await tester.pumpAndSettle();
    return navigator;
  }

  testWidgets(
    'Each marketplace card opens its own details and the menu returns to market',
    (tester) async {
      final navigator = await openMarket(tester);
      for (final (title, price, branch, category) in [
        ('كتاب Clean Code', '120 ريال', 'الزاهر', 'الكتب'),
        ('حاسبة كاسيو العلمية fx-82MS', '60 ريال', 'العابدية', 'الأجهزة'),
        ('حاسبة روكو الصغيرة', '25 ريال', 'الزاهر', 'الأجهزة'),
      ]) {
        await tester.ensureVisible(find.text(title));
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(find.byType(ListingDetails), findsOneWidget);
        final selected = tester
            .widget<ListingDetails>(find.byType(ListingDetails))
            .listing!;
        expect(selected.title, title);
        expect(find.text(selected.detailTitle ?? title), findsOneWidget);
        expect(find.text(price), findsOneWidget);
        expect(
          find.text(
            selected.pickupLocation.isEmpty ? branch : selected.pickupLocation,
          ),
          findsOneWidget,
        );
        expect(selected.category, category);
        expect(navigator.canPop(), isTrue);
        await tester.tap(find.byTooltip('فتح القائمة'));
        await tester.pumpAndSettle();
        expect(find.text('إعلاناتي'), findsOneWidget);
        await tester.tap(find.text('سوق الطلاب'));
        await tester.pumpAndSettle();
        expect(find.byType(HomePage), findsOneWidget);
      }
    },
  );

  testWidgets(
    'Opening a filtered listing preserves search and category on return',
    (tester) async {
      final navigator = await openMarket(tester);
      await tester.tap(find.text('أجهزة'));
      await tester.enterText(find.byType(TextField), 'fx-82');
      await tester.pumpAndSettle();
      await tester.tap(find.text('حاسبة كاسيو العلمية fx-82MS'));
      await tester.pumpAndSettle();
      expect(find.byType(ListingDetails), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'fx-82',
      );
      expect(find.text('1 إعلانات'), findsOneWidget);
      expect(find.text('كتاب Clean Code'), findsNothing);
      expect(find.text('حاسبة كاسيو العلمية fx-82MS'), findsOneWidget);
    },
  );

  testWidgets(
    'A details route without listing data shows an unavailable state',
    (tester) async {
      final navigator = await openMarket(tester);
      navigator.pushNamed(listingDetailsRoute);
      await tester.pumpAndSettle();
      expect(find.text('الإعلان غير متاح'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Figma details are read-only and Copy uses this seller phone', (
    tester,
  ) async {
    await openMarket(tester);
    await tester.tap(find.text('حاسبة كاسيو العلمية fx-82MS'));
    await tester.pumpAndSettle();
    expect(
      find.text('آلة حاسبة علمية من ماركة كاسيو Casio fx-82MS (الجيل الثاني)'),
      findsOneWidget,
    );
    expect(
      find.text(
        'آلة حاسبة علمية من كاسيو، مستعملة بكرتونها الأصلي ولم تستخدم ومعها ملحقاتها.',
      ),
      findsOneWidget,
    );
    expect(find.text('العابدية - المحور الأكاديمي'), findsOneWidget);
    expect(find.text('عبدالواحد عمار'), findsOneWidget);
    expect(find.text('جامعة أم القرى'), findsOneWidget);
    expect(find.text('054 998 1224'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
    expect(find.text('نشر الإعلان'), findsNothing);
    String? copiedPhone;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedPhone = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.ensureVisible(find.text('نسخ'));
    await tester.tap(find.text('نسخ'));
    await tester.pumpAndSettle();
    expect(copiedPhone, '0549981224');
    expect(find.text('تم نسخ رقم البائع'), findsOneWidget);
  });

  testWidgets(
    'Missing seller contact is not replaced with another listing phone',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ListingDetails(
            listing: MarketListing(
              'كتاب',
              '120 ريال',
              'الزاهر',
              'الكتب',
              Icons.book,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('لم يُضف وصف للإعلان'), findsOneWidget);
      expect(find.text('غير متاح'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'نسخ'))
            .onPressed,
        isNull,
      );
    },
  );

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (390.0, 2.0),
    (900.0, 1.0),
  ]) {
    testWidgets('Details fit width $width at text scale $scale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const ListingDetails(
            listing: MarketListing(
              'عنوان طويل للإعلان مع وصف المنتج',
              '60 ريال',
              'العابدية',
              'الأجهزة',
              Icons.calculate_outlined,
              description: 'وصف المنتج المعروض للبيع.',
              pickupLocation: 'العابدية - المحور الأكاديمي',
              sellerName: 'عبدالواحد عمار',
              sellerUniversity: 'جامعة أم القرى',
              sellerPhone: '0549981224',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('نسخ'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
