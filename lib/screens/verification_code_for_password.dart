import 'package:flutter/material.dart';

import '../models/demo_accounts.dart';
import '../widgets/verification_code_form.dart';
import 'new_password_screen.dart';

class VerificationCodeForPassword extends StatelessWidget {
  const VerificationCodeForPassword({super.key, this.email = ''});

  final String email;

  bool _verify(BuildContext context, String code) {
    final student = DemoAccounts.find(email);
    if (code != DemoAccounts.code || student == null) return false;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => NewPasswordScreen(student)),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) => VerificationCodeForm(
    email: email,
    title: 'نسيت كلمة المرور؟',
    titleSize: 29,
    confirmLabel: 'التحقق من الرمز',
    errorMessage: 'الرمز خاطئ',
    onVerify: (code) => _verify(context, code),
  );
}
