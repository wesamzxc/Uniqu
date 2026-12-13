import 'package:flutter/material.dart';

import '../account/demo_accounts.dart';
import '../reusable_widgets/account_layout.dart';
import '../reusable_widgets/auth_fields.dart';
import '../reusable_widgets/auth_page.dart';
import '../reusable_widgets/password_field.dart';
import '../reusable_widgets/primary_action_button.dart';
import 'ForgetPassword.dart';
import 'RegisterScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _UniquState();
}

class _UniquState extends State<LoginScreen> {
  static const Color _errorColor = Color(0xFFB3261E);

  static const String _errorMessage =
      'تأكد من البريد وكلمة المرور ثم حاول مجددًا';

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Empty fields: show the same message without calling Firebase
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = _errorMessage);
      return;
    }

    setState(() => _error = null);

    if (!DemoAccounts.signIn(email, password)) {
      setState(() => _error = _errorMessage);
      return;
    }
    accountHome(context);
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      footer: const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Text(
          'سوق طلاب جامعة أم القرى.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF5B666B),
            fontSize: 12,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      children: [
        const SizedBox(height: 60),
        const Text(
          'تسجيل الدخول',
          style: TextStyle(
            color: Colors.black,
            fontSize: 32,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 32),
        const AuthFieldLabel('البريد الجامعي'),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => _clearError(),
          style: authInputStyle,
          decoration: authInputDecoration('بريدك الجامعي في جامعة أم القرى'),
        ),
        const SizedBox(height: 24),
        const AuthFieldLabel('كلمة المرور'),
        const SizedBox(height: 8),
        PasswordField(
          controller: _passwordController,
          onChanged: (_) => _clearError(),
          style: authInputStyle,
          decoration: authInputDecoration('أدخل كلمة المرور'),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ForgetPassword()),
            );
          },
          child: const Text(
            'نسيت كلمة المرور؟',
            style: TextStyle(
              color: Colors.black,
              fontSize: 12,
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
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
        PrimaryActionButton(
          height: 54,
          onPressed: _login,
          label: 'تسجيل الدخول',
          icon: Icons.arrow_back,
          iconSize: 22,
          pinIconToLeft: true,
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'جديد على يونكيو؟',
              style: TextStyle(
                color: Color(0xFF536454),
                fontSize: 15,
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.w400,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
              child: const Text(
                'إنشاء حساب',
                style: TextStyle(
                  color: Color(0xFF244834),
                  fontSize: 15,
                  fontFamily: 'Tajawal',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
