import 'package:flutter/material.dart';

import '../account/demo_accounts.dart';
import '../reusable_widgets/auth_fields.dart';
import '../reusable_widgets/auth_page.dart';
import '../reusable_widgets/password_field.dart';
import '../reusable_widgets/primary_action_button.dart';
import 'VerificationCode.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const Color _helper = Color(0xFF5B666B);
  static const Color _errorColor = Color(0xFFB3261E);

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    // Any empty field
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      setState(() => _error = 'أكمل الاسم والبريد الجامعي وكلمتي المرور.');
      return;
    }

    // Password rule from the helper text: 8+ characters including a number
    if (password.length < 8 || !password.contains(RegExp(r'[0-9]'))) {
      setState(
        () => _error = 'كلمة المرور يجب أن تكون ٨ أحرف على الأقل وتتضمن رقمًا.',
      );
      return;
    }

    if (password != confirm) {
      setState(() => _error = 'كلمتا المرور غير متطابقتين.');
      return;
    }

    setState(() => _error = null);

    if (DemoAccounts.find(email) != null) {
      setState(() => _error = 'هذا البريد مسجّل مسبقًا');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            VerificationCode(email: email, name: name, password: password),
      ),
    );
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  Widget _helperText(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: _helper,
        fontSize: 12,
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      children: [
        const SizedBox(height: 40),
        const Text(
          'حياك الله',
          style: TextStyle(
            color: Colors.black,
            fontSize: 30,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'خلّنا ننشئ حسابك ببريدك الجامعي.',
          style: TextStyle(
            color: _helper,
            fontSize: 14,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 24),

        // Full name
        const AuthFieldLabel('الاسم الكامل'),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => _clearError(),
          style: authInputStyle,
          decoration: authInputDecoration('اسمك الثلاثي'),
        ),
        const SizedBox(height: 20),

        // University email
        const AuthFieldLabel('البريد الجامعي'),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => _clearError(),
          style: authInputStyle,
          decoration: authInputDecoration('بريدك الجامعي في جامعة أم القرى'),
        ),
        const SizedBox(height: 6),
        _helperText('استخدم بريدك الإلكتروني الجامعي.'),
        const SizedBox(height: 20),

        // Password
        const AuthFieldLabel('كلمة المرور'),
        const SizedBox(height: 8),
        PasswordField(
          controller: _passwordController,
          onChanged: (_) => _clearError(),
          style: authInputStyle,
          decoration: authInputDecoration('أنشئ كلمة مرور قوية'),
        ),
        const SizedBox(height: 6),
        _helperText('٨ أحرف على الأقل، تتضمن رقمًا.'),
        const SizedBox(height: 20),

        // Confirm password
        const AuthFieldLabel('تأكيد كلمة المرور'),
        const SizedBox(height: 8),
        PasswordField(
          controller: _confirmController,
          onChanged: (_) => _clearError(),
          style: authInputStyle,
          decoration: authInputDecoration('أعد إدخال كلمة المرور'),
        ),

        // Error message, right under the confirm box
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
        const SizedBox(height: 24),

        // Button
        PrimaryActionButton(
          height: 54,
          onPressed: _sendCode,
          label: 'إرسال رمز التحقق',
          icon: Icons.arrow_back,
          iconSize: 22,
          pinIconToLeft: true,
        ),
        const SizedBox(height: 16),

        // Note under the button
        const Center(
          child: Text(
            'سنرسل رمزًا من أربعة أرقام إلى بريدك الجامعي.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF586456),
              fontSize: 11,
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
