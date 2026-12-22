import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/core/app_routes.dart';
import 'package:uniqu/main.dart';
import 'package:uniqu/widgets/uniqu_wordmark.dart';

import 'support/test_backend.dart';

import 'package:uniqu/screens/account_info.dart';
import 'package:uniqu/screens/add_listing.dart';
import 'package:uniqu/screens/edit_listing.dart';
import 'package:uniqu/screens/home_page.dart';
import 'package:uniqu/screens/login_screen.dart';
import 'package:uniqu/screens/my_listings.dart';
import 'package:uniqu/screens/profile_screen.dart';
import 'package:uniqu/widgets/hamburger_menu.dart';

void main() {
  late TestBackend backend;
  setUp(() => backend = TestBackend());

  testWidgets('Listing validation, feedback and logo navigation', (
    tester,
  ) async {
    await tester.pumpWidget(MainApp(backend: backend));
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    Future<void> press(String label) async {
      final button = find.text(label).last;
      await tester.pumpAndSettle();
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    final owned = backend.listings;
    navigator.pushNamed(addListingRoute);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('فتح القائمة'));
    await tester.pumpAndSettle();
    expect(find.byType(HamburgerMenu), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();
    const picker = MethodChannel('plugins.flutter.io/image_picker');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(picker, (call) async {
      expect(call.method, 'pickMultiImage');
      return [
        'assets/images/products/arduino.webp',
        'assets/images/products/book.jpg',
      ];
    });
    addTearDown(() => messenger.setMockMethodCallHandler(picker, null));
    expect(
      tester.getCenter(find.byIcon(Icons.publish_rounded)).dx,
      lessThan(tester.getTopLeft(find.text('نشر الإعلان')).dx),
    );
    await press('+');
    final fields = find.byType(TextField);
    final phoneField = fields.at(3);
    await press('نشر الإعلان');
    expect(find.text('الرجاء كتابة عنوان للإعلان'), findsOneWidget);
    expect(find.text('الرجاء كتابة وصف للمنتج'), findsOneWidget);
    await tester.enterText(fields.first, 'اب');
    await tester.enterText(fields.at(2), 'و' * 9);
    await tester.pump();
    expect(find.textContaining('العنوان قصير'), findsOneWidget);
    expect(find.textContaining('الوصف قصير'), findsOneWidget);
    await tester.enterText(fields.first, 'ا' * 46);
    await tester.enterText(fields.at(2), 'و' * 501);
    await tester.pump();
    expect(find.textContaining('العنوان طويل'), findsOneWidget);
    expect(find.textContaining('تجاوزت الحد'), findsOneWidget);
    await tester.enterText(fields.first, 'ا' * 45);
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), 'و' * 500);
    await tester.pump();
    expect(find.textContaining('العنوان طويل'), findsNothing);
    expect(find.textContaining('تجاوزت الحد'), findsNothing);
    await tester.enterText(fields.at(2), 'طقم أردوينو بحالة ممتازة');
    await tester.enterText(fields.first, '١٢٣ 456');
    await press('نشر الإعلان');
    expect(find.textContaining('حرف واحد'), findsOneWidget);
    await tester.enterText(fields.first, 'Arduino 123');
    await tester.enterText(fields.at(1), '150');
    await tester.enterText(phoneField, '0123');
    await press('نشر الإعلان');
    expect(find.textContaining('صيغة الرقم'), findsOneWidget);
    final phone = tester.widget<TextField>(phoneField);
    expect(phone.textDirection, TextDirection.ltr);
    expect(phone.textAlign, TextAlign.right);
    expect(phone.keyboardType, TextInputType.phone);
    await tester.enterText(phoneField, '٠٥٠-٨٧٤ ٩٩٥٩a');
    expect(find.text('050 874 9959'), findsOneWidget);
    await tester.enterText(phoneField, '0509876543');
    expect(find.text('050 987 6543'), findsOneWidget);
    await tester.enterText(fields.last, 'البوابة الشرقية');
    await press('نشر الإعلان');
    expect(find.text('يرجى اختيار الفرع'), findsOneWidget);
    final branch = find.text('اختر الفرع');
    await tester.ensureVisible(branch);
    await tester.tap(branch);
    await tester.pumpAndSettle();
    void checkBranchMenu() {
      final items = find.byType(PopupMenuItem<String>);
      expect(items, findsNWidgets(7));
      expect(tester.getSize(items.first).width, 84);
      final pin = find.byIcon(Icons.location_on_outlined);
      expect(find.descendant(of: items, matching: pin), findsNothing);
      final label = find.text('الفرع');
      expect(tester.getCenter(pin).dx, greaterThan(tester.getCenter(label).dx));
      expect(
        tester.getCenter(label).dy,
        lessThan(tester.getCenter(find.text('موقع الاستلام')).dy),
      );
      expect(
        tester.getBottomLeft(items.last).dy - tester.getTopLeft(items.first).dy,
        lessThanOrEqualTo(224),
      );
    }

    checkBranchMenu();
    await press('العابدية');
    final publish = find.text('نشر الإعلان');
    await tester.ensureVisible(publish);
    await tester.pumpAndSettle();
    await tester.tap(publish);
    await tester.pump();
    expect(find.text('جارٍ نشر إعلانك…'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('جارٍ نشر إعلانك…'), findsNothing);
    expect(find.text('تم نشر الإعلان'), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.add_circle_outline_rounded)).dx,
      lessThan(tester.getTopLeft(find.text('إضافة إعلان جديد')).dx),
    );
    expect(owned.first.imageUrls, hasLength(2));
    expect(owned.first.branch, 'العابدية');
    expect(owned.first.pickupLocation, 'البوابة الشرقية');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('تم نشر الإعلان'), findsNothing);
    await press('Arduino 123');
    await tester.pumpAndSettle();
    final editBranch = find.byTooltip('اختيار الفرع');
    await tester.ensureVisible(editBranch);
    await tester.tap(editBranch);
    await tester.pumpAndSettle();
    checkBranchMenu();
    navigator.pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(Icons.close).first);
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    await tester.enterText(fields.first, '1234');
    await press('حفظ التعديلات');
    expect(find.textContaining('حرف واحد'), findsOneWidget);
    await tester.enterText(fields.first, 'كتاب 123');
    await press('حفظ التعديلات');
    expect(find.text('تم حفظ تعديلات الإعلان'), findsOneWidget);
    expect(find.text('كتاب 123'), findsOneWidget);
    await press('uniqu');
    expect(find.text('تم حفظ تعديلات الإعلان'), findsNothing);
    expect(find.text('كتاب 123'), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);
    expect(navigator.canPop(), isFalse);
    await press('كتاب 123');
    expect(owned.first.imageUrls, ['assets/images/products/book.jpg']);
    expect(
      find.image(const AssetImage('assets/images/products/book.jpg')),
      findsOneWidget,
    );
    expect(find.byType(PageView), findsNothing);

    navigator.pushNamed(myListingsRoute);
    await tester.pumpAndSettle();
    await press('كتاب 123');
    await press('حذف الإعلان');
    await press('حذف');
    expect(owned, isEmpty);
    expect(find.text('لا توجد لديك إعلانات حالياً.'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.text('تم حذف الإعلان'), findsOneWidget);
    expect(
      tester.getTopRight(find.byIcon(Icons.check_circle_rounded)).dx,
      lessThan(tester.getTopLeft(find.text('تم حذف الإعلان')).dx),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('تم حذف الإعلان'), findsNothing);
  });

  testWidgets('Every hamburger destination replaces the current screen', (
    tester,
  ) async {
    await tester.pumpWidget(MainApp(backend: backend));
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    for (final (label, screen) in [
      ('حسابي', ProfileScreen),
      ('سوق الطلاب', HomePage),
      ('إعلاناتي', MyListings),
      ('عن التطبيق', AccountInfo),
      ('الشروط والخصوصية', AccountInfo),
    ]) {
      navigator.pushNamedAndRemoveUntil(myListingsRoute, (_) => false);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      final button = find.descendant(
        of: find.byType(HamburgerMenu),
        matching: find.text(label),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      expect(
        tester.getCenter(find.byType(UniquWordmark)).dx,
        closeTo(
          tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
          0.5,
        ),
      );
      expect(
        find.text('كل الفروع'),
        screen == HomePage ? findsOneWidget : findsNothing,
      );
      expect(find.byType(HamburgerMenu), findsNothing);
      expect(navigator.canPop(), isFalse);
      if (label.startsWith('الشروط')) {
        expect(
          tester.widget<AccountInfo>(find.byType(AccountInfo)).privacy,
          isTrue,
        );
      }
      // Every destination opens the same shared menu, including account pages.
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.byType(HamburgerMenu), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
      navigator.pop();
      await tester.pumpAndSettle();
    }

    // The shared menu on account pages can return to the listing flow too.
    await tester.tap(find.byTooltip('فتح القائمة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعلاناتي'));
    await tester.pumpAndSettle();
    expect(find.byType(MyListings), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(backend.account, isNotNull);
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نعم'));
    await tester.pumpAndSettle();
    expect(backend.account, isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(navigator.canPop(), isFalse);
  });

  testWidgets(
    'Listing forms use registered routes and Back returns to listings',
    (tester) async {
      await tester.pumpWidget(MainApp(backend: backend));
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      navigator.pushNamedAndRemoveUntil(myListingsRoute, (_) => false);
      await tester.pumpAndSettle();
      for (final (route, screen) in [
        (addListingRoute, AddListing),
        (editListingRoute, EditListing),
      ]) {
        navigator.pushNamed(route);
        await tester.pumpAndSettle();
        expect(find.byType(screen), findsOneWidget);
        expect(
          tester.getCenter(find.byType(UniquWordmark)).dx,
          closeTo(
            tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
            0.5,
          ),
        );
        expect(
          find.text('كل الفروع'),
          screen == HomePage ? findsOneWidget : findsNothing,
        );
        navigator.pop();
        await tester.pumpAndSettle();
        expect(find.byType(MyListings), findsOneWidget);
      }
    },
  );

  testWidgets('Signed-out profile navigation opens login without crashing', (
    tester,
  ) async {
    backend.account = null;
    await tester.pumpWidget(MainApp(backend: backend));
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pushNamed(profileRoute);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
