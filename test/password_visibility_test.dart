import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:uniqu/account/account_screens.dart';
import 'package:uniqu/account/demo_accounts.dart';
import 'package:uniqu/reusable_widgets/login_card.dart';
import 'package:uniqu/screens/DeleteAccount.dart';
import 'package:uniqu/screens/LoginScreen.dart';
import 'package:uniqu/screens/RegisterScreen.dart';

void main() {
  final screens = [
    ('login', const LoginScreen(), 1),
    ('registration', const RegisterScreen(), 2),
    ('account deletion', const DeleteAccount(), 1),
    ('login card', const Scaffold(body: LoginCard()), 1),
  ];
  for (final (name, screen, count) in screens) {
    testWidgets('$name masks and reveals each password independently', (
      tester,
    ) async {
      await tester.pumpWidget(MaterialApp(home: screen));
      expect(find.byTooltip('إظهار كلمة المرور'), findsNWidgets(count));
      final forms = find.byType(TextFormField);
      expect(forms, findsNWidgets(count));
      for (var i = 0; i < count; i++) {
        final form = forms.at(i);
        final eye = find.descendant(
          of: form,
          matching: find.byType(IconButton),
        );
        final input = find.descendant(
          of: form,
          matching: find.byType(EditableText),
        );
        EditableText field() => tester.widget<EditableText>(input);
        await tester.ensureVisible(form);
        await tester.enterText(form, 'Uniqu-test-$i');
        expect(field().obscureText, isTrue);
        expect(field().obscuringCharacter, '*');
        const cursor = TextSelection.collapsed(offset: 3);
        field().controller.selection = cursor;
        for (final hidden in [false, true]) {
          await tester.tap(eye);
          await tester.pumpAndSettle();
          expect(field().obscureText, hidden);
          expect(field().controller.text, 'Uniqu-test-$i');
          expect(field().controller.selection, cursor);
          expect(
            find.byIcon(Icons.visibility_off_outlined),
            findsNWidgets(hidden ? count : count - 1),
          );
          expect(
            find.byTooltip('إخفاء كلمة المرور'),
            findsNWidgets(hidden ? 0 : 1),
          );
        }
      }
    });
  }

  testWidgets('Each eye shows, then masks, only its own password', (
    tester,
  ) async {
    final student = DemoStudent('student@example.com', 'طالب', 'original123');
    await tester.pumpWidget(MaterialApp(home: NewPasswordScreen(student)));
    final inputs = find.byType(EditableText);
    final forms = find.byType(TextFormField);
    await tester.enterText(forms.first, 'Uniqu123');
    await tester.enterText(forms.last, 'Other456');
    for (final field in tester.widgetList<EditableText>(inputs)) {
      expect(field.obscureText, isTrue);
      expect(field.obscuringCharacter, '*');
    }
    expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
    for (final index in [0, 1]) {
      final button = find.descendant(
        of: forms.at(index),
        matching: find.byType(IconButton),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(inputs.at(index)).obscureText,
        isFalse,
      );
      expect(
        tester.widget<EditableText>(inputs.at(1 - index)).obscureText,
        isTrue,
      );
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
    }
    expect(
      tester.widget<EditableText>(inputs.first).controller.text,
      'Uniqu123',
    );
    expect(
      tester.widget<EditableText>(inputs.last).controller.text,
      'Other456',
    );
  });
}
