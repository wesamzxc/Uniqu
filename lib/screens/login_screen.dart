import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_page.dart';
import '../widgets/field_error.dart';
import '../widgets/primary_action_button.dart';
import 'forget_password.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _UniquState();
}

class _UniquState extends State<LoginScreen> {
  static const String _errorMessage =
      'تأكد من البريد وكلمة المرور ثم حاول مجددًا';

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    // Empty fields: show the same message without calling Firebase
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = _errorMessage);
      return;
    }

    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await BackendScope.of(context).signIn(email, password);
      if (mounted) accountHome(context);
    } catch (_) {
      if (mounted) setState(() => _error = _errorMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      header: const AuthHeader(showAppearance: true),
      footer: Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Text(
          'سوق طلاب جامعة أم القرى.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 12,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      children: [
        const SizedBox(height: 60),
        Text(
          'تسجيل الدخول',
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 32,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 32),
        UniversityEmailField(
          controller: _emailController,
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 24),
        AuthPasswordField(
          label: 'كلمة المرور',
          controller: _passwordController,
          onChanged: (_) => _clearError(),
          hint: 'أدخل كلمة المرور',
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Icons.lock_reset_rounded, size: 17),
          style: TextButton.styleFrom(
            alignment: Alignment.centerRight,
            foregroundColor: context.heading,
            padding: EdgeInsets.zero,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ForgetPassword()),
            );
          },
          label: Text(
            'نسيت كلمة المرور؟',
            style: TextStyle(
              color: context.colors.onSurface,
              fontSize: 12,
              fontFamily: 'UniquTajawal',
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          FieldError(_error!),
        ],
        const SizedBox(height: 24),
        PrimaryActionButton(
          flat: true,
          height: 54,
          onPressed: _busy ? null : _login,
          label: 'تسجيل الدخول',
          icon: Icons.login,
          iconSize: 22,
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'جديد على يونكيو؟',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 15,
                fontFamily: 'UniquTajawal',
                fontWeight: FontWeight.w400,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: Text(
                'إنشاء حساب',
                style: TextStyle(
                  color: context.heading,
                  fontSize: 15,
                  fontFamily: 'UniquTajawal',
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
