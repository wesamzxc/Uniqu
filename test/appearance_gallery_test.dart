import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:uniqu/widgets/uniqu_wordmark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/main.dart';
import 'package:uniqu/screens/add_listing.dart';
import 'package:uniqu/screens/register_screen.dart';
import 'package:uniqu/widgets/product_gallery.dart';
import 'package:uniqu/widgets/hamburger_menu.dart';

import 'support/test_backend.dart';

void main() {
  testWidgets('Last u and icon tile render the same login sage', (t) async {
    final loader = FontLoader('UniquLogo')
      ..addFont(rootBundle.load('assets/fonts/roboto_black.ttf'));
    await t.runAsync(loader.load);
    for (final mode in [Brightness.light, Brightness.dark]) {
      final key = GlobalKey();
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: mode),
          themeAnimationDuration: Duration.zero,
          home: Center(
            child: RepaintBoundary(
              key: key,
              child: const UniquWordmark(size: 40),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = boundary.toImageSync(pixelRatio: 3);
      final bytes = await t.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
      );
      int pixel(int x, int y) => bytes!.getUint32((y * image.width + x) * 4);
      final tileColor = pixel(image.width - 18, image.height ~/ 2);
      expect(tileColor, 0x799e70ff);
      final wordWidth = (t.getSize(find.byType(FittedBox).first).width * 3)
          .round();
      int matching = 0;
      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < wordWidth; x++) {
          if (pixel(x, y) == tileColor) matching++;
        }
      }
      expect(matching, greaterThan(100));
      image.dispose();
    }
  });

  Future<void> open(WidgetTester t, {bool loggedIn = true}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MainApp(backend: TestBackend(signedIn: loggedIn, showSamples: true)),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('Startup shows the brand then opens the login page', (t) async {
    await t.pumpWidget(
      MainApp(backend: TestBackend(signedIn: false), showSplash: true),
    );
    final icon = find.byKey(const ValueKey('uniqu-tile'));
    expect(icon, findsOneWidget);
    expect(find.text('uniqu'), findsOneWidget);
    expect(t.getCenter(icon).dy, closeTo(300, 1));
    expect(find.byType(TextField), findsNothing);
    await t.pump(const Duration(milliseconds: 1200));
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsWidgets);
    expect(icon, findsOneWidget);
  });

  testWidgets('Compact popover and clamped scrolling across screen widths', (
    t,
  ) async {
    await open(t);
    final market = t.element(find.byType(CustomScrollView));
    expect(
      ScrollConfiguration.of(market).getScrollPhysics(market),
      isA<ClampingScrollPhysics>(),
    );
    await t.drag(find.byType(CustomScrollView), const Offset(0, 180));
    await t.pumpAndSettle();
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    await tap(t, find.byIcon(Icons.menu));
    for (final width in [320.0, 390.0, 600.0]) {
      t.view.physicalSize = Size(width, 844);
      await t.pumpAndSettle();
      final menu = t.getRect(find.byType(HamburgerMenu));
      expect(menu.width, lessThanOrEqualTo(136));
      expect(find.text('فاتح'), findsNothing);
      expect(find.text('داكن'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(HamburgerMenu),
          matching: find.byType(Icon),
        ),
        findsNWidgets(3),
      );
      expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
      expect(menu.height, lessThanOrEqualTo(844 / 3));
      expect(
        menu.top,
        greaterThan(t.getBottomRight(find.byIcon(Icons.menu)).dy),
      );
      expect(find.text('مظهر التطبيق'), findsNothing);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
      expect(
        t.getRect(find.byIcon(Icons.light_mode_outlined)).center.dx,
        greaterThan(t.getRect(find.byIcon(Icons.dark_mode_outlined)).center.dx),
      );
      expect(
        t.getTopLeft(find.byIcon(Icons.dark_mode_outlined)).dx,
        greaterThan(width / 2),
      );
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    }
    await t.tapAt(const Offset(10, 400));
    await t.pumpAndSettle();
    expect(find.byType(HamburgerMenu), findsNothing);
  });
  testWidgets('Login and registration share the bulb and preserve inputs', (
    t,
  ) async {
    await open(t, loggedIn: false);
    await t.enterText(find.byType(TextField).first, 'student');
    await tap(t, find.byIcon(Icons.lightbulb_outline));
    expect(find.text('student'), findsOneWidget);
    expect(
      Theme.of(t.element(find.text('uniqu'))).scaffoldBackgroundColor,
      const Color(0xFF111713),
    );
    await tap(t, find.text('إنشاء حساب'));
    expect(find.byType(RegisterScreen), findsOneWidget);
    await tap(t, find.byIcon(Icons.lightbulb));
    expect(
      Theme.of(t.element(find.text('uniqu'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('Switching in the drawer swaps the banner and keeps navigation', (
    t,
  ) async {
    await open(t);
    final art = find.image(const AssetImage('assets/images/banners/ivory.png'));
    final button = find.bySemanticsLabel('أضف إعلان');
    expect(art, findsOneWidget);
    final lightBounds = t.getRect(art);
    final hitArea = t.getRect(button);
    await tap(t, find.byIcon(Icons.menu));
    await tap(t, find.byIcon(Icons.dark_mode_outlined));
    await tap(t, find.text('سوق الطلاب'));
    expect(art, findsNWidgets(2));
    expect(t.getRect(art.first), lightBounds);
    expect(t.getRect(art.last), lightBounds);
    expect(t.getRect(button), hitArea);
    await tap(t, find.bySemanticsLabel('أضف إعلان'));
    expect(
      Theme.of(t.element(find.byType(AddListing))).colorScheme.surface,
      const Color(0xFF1A231E),
    );
  });

  testWidgets('One photo fills the width without thumbnails or counter', (
    t,
  ) async {
    await open(t);
    await tap(t, find.text('كتاب Clean Code'));
    expect(t.getSize(find.byType(ProductPhoto)).width, 390);
    expect(find.byType(PageView), findsNothing);
    expect(find.byKey(const ValueKey('thumbnail-0')), findsNothing);
    expect(find.text('1 / 1'), findsNothing);
    await tap(t, find.byType(ProductPhoto));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(
      t.getSize(find.byType(InteractiveViewer)),
      t.view.physicalSize / t.view.devicePixelRatio,
    );
    await tap(t, find.byTooltip('إغلاق الصور'));
    expect(find.byType(ProductGallery), findsOneWidget);
  });

  testWidgets('Thumbnails, swipes, fullscreen and pinch stay in sync', (
    t,
  ) async {
    await open(t);
    await tap(t, find.text('حاسبة كاسيو العلمية fx-82MS'));
    expect(find.text('1 / 3'), findsOneWidget);
    await t.drag(find.byType(PageView), const Offset(255, 0));
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('thumbnail-2')));
    expect(find.text('3 / 3'), findsOneWidget);
    await tap(t, find.byType(PageView));
    await t.pumpAndSettle();
    await t.drag(find.byType(PageView), const Offset(-270, 0));
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    final center = t.getCenter(find.byType(PageView));
    final left = await t.startGesture(center - const Offset(20, 0));
    final right = await t.startGesture(center + const Offset(20, 0));
    await left.moveBy(const Offset(-45, 0));
    await right.moveBy(const Offset(45, 0));
    await t.pump();
    await left.up();
    await right.up();
    await t.pumpAndSettle();
    final viewer = t.widget<InteractiveViewer>(
      find.byType(InteractiveViewer).hitTestable(),
    );
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1),
    );
    await tap(t, find.byTooltip('إغلاق الصور'));
    expect(find.text('2 / 3'), findsOneWidget);
  });
}
