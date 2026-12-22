import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import '../data/marketplace_backend.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_page.dart';
import '../widgets/field_error.dart';
import '../widgets/primary_action_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_busy) return;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    // Any empty field
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      setState(() => _error = 'أكمل الاسم والبريد الإلكتروني وكلمتي المرور.');
      return;
    }

    // Password rule from the helper text: 8+ characters including a number
    if (password.length < 8 || !password.contains(RegExp(r'[0-9]'))) {
      setState(
        () => _error = 'كلمة المرور يجب أن تكون 8 أحرف على الأقل وتتضمن رقمًا.',
      );
      return;
    }

    if (password != confirm) {
      setState(() => _error = 'كلمتا المرور غير متطابقتين.');
      return;
    }

    if (!isAllowedEmail(email)) {
      setState(() => _error = 'استخدم بريد جامعة أم القرى على uqu.edu.sa.');
      return;
    }


    if (name.length > 40) {
      setState(() => _error = 'اسم الطالب الثلاثي طويل جدًا');
      return;
    }

    if (name.length < 11) {
      setState(() => _error = 'اسم الطالب الثلاثي قصير جدًا');
      return;
    }

    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await BackendScope.of(context).register(email, password, name);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        verifyEmailRoute,
        (_) => false,
        arguments: true,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = error.code == 'email-already-in-use'
            ? 'هذا البريد مسجّل مسبقًا. يمكنك تسجيل الدخول أو استعادة كلمة المرور.'
            : 'تعذّر إنشاء الحساب. حاول مجددًا.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  Widget _helperText(String text) {
    return Text(
      text,
      style: TextStyle(
        color: context.colors.onSurfaceVariant,
        fontSize: 12,
        fontFamily: 'UniquTajawal',
        fontWeight: FontWeight.w400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      header: const AuthHeader(showAppearance: true),
      children: [
        const SizedBox(height: 40),
        Text(
          'حياك الله',
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 30,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'أنشئ حسابك ببريد جامعة أم القرى على uqu.edu.sa.',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 14,
            fontFamily: 'UniquTajawal',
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
          style: authInputStyle(context),
          decoration: authInputDecoration(context, 'اسمك الثلاثي'),
        ),
        const SizedBox(height: 20),

        // University email
        UniversityEmailField(
          controller: _emailController,
          onChanged: (_) => _clearError(),
        ),
        const SizedBox(height: 6),
        _helperText('استخدم بريدك الإلكتروني الجامعي.'),
        const SizedBox(height: 20),

        // Password
        AuthPasswordField(
          label: 'كلمة المرور',
          controller: _passwordController,
          onChanged: (_) => _clearError(),
          hint: 'أنشئ كلمة مرور قوية',
        ),
        const SizedBox(height: 6),
        _helperText('8 أحرف على الأقل، تتضمن رقمًا.'),
        const SizedBox(height: 20),

        // Confirm password
        AuthPasswordField(
          label: 'تأكيد كلمة المرور',
          controller: _confirmController,
          onChanged: (_) => _clearError(),
          hint: 'أعد إدخال كلمة المرور',
        ),

        // Error message, right under the confirm box
        if (_error != null) ...[const SizedBox(height: 8), FieldError(_error!)],
        const SizedBox(height: 24),

        // Button
        PrimaryActionButton(
          height: 54,
          onPressed: _busy ? null : _register,
          label: 'إرسال رابط التحقق',
          icon: Icons.send_outlined,
          iconSize: 22,
        ),
        const SizedBox(height: 16),

        // Note under the button
        Center(
          child: Text(
            'سنرسل رابط التحقق إلى بريدك الإلكتروني.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 11,
              fontFamily: 'UniquTajawal',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
