import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_page.dart';
import '../widgets/field_error.dart';
import '../widgets/primary_action_button.dart';
import 'verification_code_for_password.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _emailController = TextEditingController();

  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendRecoveryCode() async {
    final email = _emailController.text.trim();

    // Empty field
    if (email.isEmpty) {
      setState(() => _error = 'أدخل بريدك الجامعي.');
      return;
    }

    setState(() => _error = null);

    // TODO: ask your backend to send the 4-digit recovery code to [email],
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VerificationCodeForPassword(email: email),
      ),
    );
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      header: const AuthHeader(logoSize: 25),
      children: [
        const SizedBox(height: 24),
        Text(
          'نسيت كلمة المرور؟',
          style: TextStyle(
            color: context.heading,
            fontSize: 29,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'أدخل بريدك الجامعي ونرسل لك رمز استعادة من 4 أرقام.',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 15,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 40),
        UniversityEmailField(
          controller: _emailController,
          onChanged: (_) => _clearError(),
          recovery: true,
        ),
        // Error message under the field
        if (_error != null) ...[const SizedBox(height: 8), FieldError(_error!)],
        const SizedBox(height: 32),

        // Send recovery code button
        PrimaryActionButton(
          height: 50,
          onPressed: _sendRecoveryCode,
          label: 'إرسال رمز الاستعادة',
          icon: Icons.send_outlined,
          iconSize: 20,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
