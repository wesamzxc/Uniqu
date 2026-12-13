import 'package:flutter/material.dart';

import '../reusable_widgets/auth_page.dart';
import '../reusable_widgets/primary_action_button.dart';
import 'VerificationCodeForPassword.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  static const Color _primary = Color(0xFF384638);
  static const Color _brandGreen = Color(0xFF274833);
  static const Color _subtitle = Color(0xFF586656);
  static const Color _fieldFill = Color(0xFFFFFDF7);
  static const Color _hint = Color(0xFF68756F);
  static const Color _linkColor = Color(0xFF30412F);
  static const Color _errorColor = Color(0xFFB3261E);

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
      header: const AuthHeader(color: _brandGreen, logoSize: 25),
      children: [
        const SizedBox(height: 24),
        const Text(
          'نسيت كلمة المرور؟',
          style: TextStyle(
            color: _brandGreen,
            fontSize: 29,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'أدخل بريدك الجامعي ونرسل لك رمز استعادة من ٤ أرقام.',
          style: TextStyle(
            color: _subtitle,
            fontSize: 15,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 40),
        const Text(
          'البريد الجامعي',
          style: TextStyle(
            color: _subtitle,
            fontSize: 13,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => _clearError(),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontFamily: 'Tajawal',
          ),
          decoration: InputDecoration(
            hintText: 'بريدك الجامعي',
            hintStyle: const TextStyle(
              color: _hint,
              fontSize: 16,
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: _fieldFill,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _primary, width: 1.5),
            ),
          ),
        ),

        // Error message under the field
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: const TextStyle(
              color: _errorColor,
              fontSize: 13,
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 32),

        // Send recovery code button
        PrimaryActionButton(
          height: 50,
          onPressed: _sendRecoveryCode,
          label: 'إرسال رمز الاستعادة',
          icon: Icons.arrow_back,
          iconSize: 20,
        ),
        const SizedBox(height: 12),

        // Back to login
        Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'العودة لتسجيل الدخول',
              style: TextStyle(
                color: _linkColor,
                fontSize: 16,
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
