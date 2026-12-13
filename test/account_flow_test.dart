import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniqu/account/demo_accounts.dart';
import 'package:uniqu/main.dart';
import 'package:uniqu/screens/VerificationCodeForPassword.dart';

void main() {
  const mail = 's440000000@st.uqu.edu.sa';
  setUp(() {
    DemoAccounts.current = null;
    DemoAccounts.students[mail] = DemoStudent(
      mail,
      'أحمد محمد الحربي',
      'campus1234',
      '0551234567',
    );
  });
  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target.last);
    await tester.pumpAndSettle();
    await tester.tap(target.last);
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester t) async {
    await t.pumpWidget(const MainApp());
    await t.enterText(find.byType(TextField).at(0), mail);
    await t.enterText(find.byType(TextField).at(1), 'campus1234');
    await tap(t, find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
  }

  testWidgets(
    'Edit profile, navigate to information, cancel then confirm logout',
    (t) async {
      await login(t);
      expect(find.text(mail), findsOneWidget);
      await tap(t, find.text('تعديل بياناتي'));
      await t.enterText(
        find.byType(TextFormField).first,
        'عبدالواحد محمد الحربي',
      );
      await tap(t, find.text('حفظ التعديلات'));
      expect(find.text('تم تعديل بياناتك بنجاح'), findsOneWidget);
      await tap(t, find.text('الصفحة الرئيسية'));
      expect(find.text('عبدالواحد محمد الحربي'), findsOneWidget);
      await tap(t, find.byTooltip('فتح القائمة'));
      await tap(t, find.text('سوق الطلاب'));
      expect(find.text('سوق الطلاب'), findsOneWidget);
      await tap(t, find.byTooltip('فتح القائمة'));
      await tap(t, find.text('إعلاناتي'));
      await tap(t, find.byIcon(Icons.menu));
      await tap(t, find.text('حسابي /\nالملف الشخصي'));
      expect(find.text(mail), findsOneWidget);
      for (final item in [
        'عن Uniqu /\nالأسئلة الشائعة',
        'الشروط وسياسة\nالخصوصية',
      ]) {
        await tap(t, find.byTooltip('فتح القائمة'));
        await tap(t, find.text(item));
      }
      await tap(t, find.byTooltip('فتح القائمة'));
      await tap(t, find.text('تسجيل الخروج'));
      await tap(t, find.text('إلغاء'));
      expect(DemoAccounts.current, isNotNull);
      await tap(t, find.text('تسجيل الخروج'));
      await tap(t, find.text('نعم'));
      expect(DemoAccounts.current, isNull);
      expect(
        find.widgetWithText(ElevatedButton, 'تسجيل الدخول'),
        findsOneWidget,
      );
      expect(testerNavigator(t).canPop(), isFalse);
    },
  );
  testWidgets('Delete then register the same email with a pasted Arabic code', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await login(t);
    await tap(t, find.text('حذف حسابي'));
    await t.enterText(find.byType(TextField).last, 'campus1234');
    await tap(t, find.text('حذف حسابي نهائيًا'));
    await tap(t, find.text('متابعة'));
    expect(DemoAccounts.find(mail), isNull);
    expect(DemoAccounts.signIn(mail, 'campus1234'), isFalse);
    await tap(t, find.text('إنشاء حساب'));
    final fields = find.byType(TextField);
    for (final entry in [
      'طالب جديد',
      mail,
      'second123',
      'second123',
    ].asMap().entries) {
      await t.enterText(fields.at(entry.key), entry.value);
    }
    await tap(t, find.text('إرسال رمز التحقق'));
    await t.enterText(fields.first, '١٢٣٤');
    await tap(t, find.text('تأكيد ودخول'));
    expect(find.text('رمز التحقق خاطئ'), findsOneWidget);
    await t.enterText(fields.at(1), '٧٠٧٢');
    await tap(t, find.text('تأكيد ودخول'));
    expect(find.text('الملف الشخصي'), findsOneWidget);
    expect(find.text('طالب جديد'), findsOneWidget);
    expect(DemoAccounts.signIn(mail, 'second123'), isTrue);
  });

  testWidgets(
    'Recovery code leads to the shared password form and enforces the rules',
    (t) async {
      await t.pumpWidget(const MainApp());
      testerNavigator(t).push(
        MaterialPageRoute<void>(
          builder: (_) => const VerificationCodeForPassword(email: mail),
        ),
      );
      await t.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        await t.enterText(find.byType(TextField).at(i), DemoAccounts.code[i]);
      }
      await tap(t, find.text('التحقق من الرمز'));
      await t.enterText(find.byType(TextFormField).first, 'abc');
      await tap(t, find.text('حفظ كلمة المرور'));
      expect(find.text('كلمة المرور لا تحقق الشروط'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).first, 'Student123');
      await t.enterText(find.byType(TextFormField).last, 'other123');
      await tap(t, find.text('حفظ كلمة المرور'));
      expect(find.text('كلمة المرور غير متطابقة'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).last, 'Student123');
      await tap(t, find.text('حفظ كلمة المرور'));
      expect(find.text('تم تعديل كلمة المرور'), findsOneWidget);
      await tap(t, find.text('تسجيل الدخول'));
      expect(DemoAccounts.signIn(mail, 'campus1234'), isFalse);
      expect(DemoAccounts.signIn(mail, 'Student123'), isTrue);
    },
  );
}

NavigatorState testerNavigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);
