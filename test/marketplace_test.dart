import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/core/app_routes.dart';
import 'package:uniqu/data/marketplace_backend.dart';
import 'package:uniqu/screens/add_listing.dart';
import 'package:uniqu/screens/home_page.dart';
import 'package:uniqu/widgets/hamburger_menu.dart';
import 'package:uniqu/widgets/product_gallery.dart';

import 'support/test_backend.dart';

void main() {
  Future<void> openMarket(WidgetTester tester) async {
    await tester.pumpWidget(
      BackendScope(
        backend: TestBackend(showSamples: true),
        child: MaterialApp(
          home: const HomePage(),
          routes: {addListingRoute: (_) => const AddListing()},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Search, branch and category filters combine and can be cleared',
    (tester) async {
      await openMarket(tester);
      expect(find.text('3 إعلانات'), findsOneWidget);

      await tap(tester, find.text('أجهزة'));
      expect(find.text('2 إعلانات'), findsOneWidget);
      expect(find.text('كتاب Clean Code'), findsNothing);

      await tap(tester, find.byTooltip('اختيار الفرع'));
      await tap(tester, find.widgetWithText(PopupMenuItem<String>, 'الزاهر'));
      expect(find.text('1 إعلانات'), findsOneWidget);
      expect(find.text('حاسبة روكو الصغيرة'), findsOneWidget);
      expect(find.text('حاسبة كاسيو العلمية fx-82MS'), findsNothing);

      await tester.enterText(find.byType(TextField), 'Clean');
      await tester.pumpAndSettle();
      expect(find.text('لا توجد إعلانات مطابقة'), findsOneWidget);
      await tap(tester, find.text('مسح البحث والفلاتر'));
      expect(find.text('3 إعلانات'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );

      await tester.enterText(find.byType(TextField), 'CLEAN code');
      await tester.pumpAndSettle();
      expect(find.text('كتاب Clean Code'), findsOneWidget);
      expect(find.text('1 إعلانات'), findsOneWidget);
      await tap(tester, find.byTooltip('مسح البحث'));
      expect(find.text('3 إعلانات'), findsOneWidget);
    },
  );

  testWidgets('More categories select a filter and All restores the feed', (
    tester,
  ) async {
    await openMarket(tester);
    await tap(tester, find.text('المزيد'));
    await tap(tester, find.text('السكن'));
    expect(find.text('لا توجد إعلانات مطابقة'), findsOneWidget);
    expect(find.text('السكن'), findsOneWidget);
    await tap(tester, find.text('الكل'));
    expect(find.text('3 إعلانات'), findsOneWidget);
  });

  testWidgets(
    'Branch menu includes all seven locations and resets to all branches',
    (tester) async {
      await openMarket(tester);
      for (final branch in [
        'العابدية',
        'الزاهر',
        'العزيزية',
        'الليث',
        'القنفذة',
        'الجموم',
        'أضم',
      ]) {
        await tap(tester, find.byTooltip('اختيار الفرع'));
        expect(find.byIcon(Icons.expand_less), findsOneWidget);
        final items = find.byType(PopupMenuItem<String>);
        final pin = find.byIcon(Icons.location_on_outlined);
        expect(find.descendant(of: items, matching: pin), findsNothing);
        expect(
          find.descendant(of: find.byTooltip('اختيار الفرع'), matching: pin),
          findsOneWidget,
        );
        final all = find.widgetWithText(PopupMenuItem<String>, 'كل الفروع');

        expect(tester.getSize(all).width, lessThan(108));
        for (final item in [
          all,
          find.widgetWithText(PopupMenuItem<String>, branch),
        ]) {
          final label = find.descendant(of: item, matching: find.byType(Text));
          expect(
            tester.getCenter(label).dx,
            closeTo(tester.getCenter(item).dx, 0.5),
          );
        }
        await tap(tester, find.widgetWithText(PopupMenuItem<String>, branch));
        expect(find.byType(PopupMenuItem<String>), findsNothing);
        expect(find.byIcon(Icons.expand_more), findsOneWidget);
        if (branch != 'العابدية' && branch != 'الزاهر') {
          expect(find.text('لا توجد إعلانات مطابقة'), findsOneWidget);
        }
      }
      await tap(tester, find.byTooltip('اختيار الفرع'));
      await tap(
        tester,
        find.widgetWithText(PopupMenuItem<String>, 'كل الفروع'),
      );
      expect(find.text('3 إعلانات'), findsOneWidget);
      await tap(tester, find.byTooltip('اختيار الفرع'));
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
      expect(find.text('3 إعلانات'), findsOneWidget);
    },
  );

  testWidgets(
    'Add listing and the shared hamburger menu open from the market',
    (tester) async {
      await openMarket(tester);
      await tap(tester, find.byTooltip('فتح القائمة'));
      expect(find.byType(HamburgerMenu), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      await tap(tester, find.bySemanticsLabel('أضف إعلان'));
      expect(find.byType(AddListing), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
    },
  );

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (390.0, 2.0),
    (900.0, 1.0),
  ]) {
    testWidgets('Market layout fits width $width at text scale $scale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        BackendScope(
          backend: TestBackend(showSamples: true),
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const HomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final photo = find.byType(ProductPhoto).first;
      final size = tester.getSize(photo);
      expect(size.height, 120);
      final cover = tester.widget<ProductPhoto>(photo);
      expect(cover.fit, BoxFit.cover);
      expect(cover.cacheHeight, isNull);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
