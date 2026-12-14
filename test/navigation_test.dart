import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/core/app_routes.dart';
import 'package:uniqu/main.dart';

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
    await press('+');
    final fields = find.byType(TextField);
    final phoneField = fields.at(3);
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
    final branch = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(branch);
    await tester.tap(branch);
    await tester.pumpAndSettle();
    await press('العابدية');
    await press('نشر الإعلان');
    expect(find.text('تم نشر الإعلان'), findsOneWidget);
    expect(owned.first.imageUrls, hasLength(2));
    expect(owned.first.branch, 'العابدية');
    expect(owned.first.pickupLocation, 'البوابة الشرقية');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await press('Arduino 123');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    await tester.enterText(fields.first, '1234');
    await press('حفظ التعديلات ✓');
    expect(find.textContaining('حرف واحد'), findsOneWidget);
    await tester.enterText(fields.first, 'كتاب 123');
    await press('حفظ التعديلات ✓');
    expect(find.text('تم حفظ تعديلات الإعلان'), findsOneWidget);
    expect(find.text('كتاب 123'), findsOneWidget);
    await press('uniqu');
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
