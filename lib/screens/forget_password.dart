import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_page.dart';
import '../widgets/field_error.dart';
import '../widgets/primary_action_button.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _emailController = TextEditingController();

  String? _error;
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (_busy) return;
    final email = _emailController.text.trim().toLowerCase();

    // Empty field
    if (!isAllowedEmail(email)) {
      setState(() => _error = 'أدخل بريدك الإلكتروني.');
      return;
    }

    setState(() {
      _error = null;
      _sent = false;
      _busy = true;
    });
    try {
      await BackendScope.of(context).sendPasswordReset(email);
      if (mounted) setState(() => _sent = true);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'تعذّر إرسال الرابط. حاول مجددًا بعد قليل.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _clearError() {
    if (_error != null || _sent) {
      setState(() {
        _error = null;
        _sent = false;
      });
    }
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
          'أدخل بريدك الإلكتروني لطلب رابط إعادة تعيين كلمة المرور.',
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

        if (_sent)
          const Text(
            'إذا كان البريد مرتبطًا بحساب، فسيصلك رابط إعادة تعيين كلمة المرور.',
          ),
        PrimaryActionButton(
          height: 50,
          onPressed: _busy ? null : _sendResetLink,
          label: 'إرسال رابط الاستعادة',
          icon: Icons.send_outlined,
          iconSize: 20,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
