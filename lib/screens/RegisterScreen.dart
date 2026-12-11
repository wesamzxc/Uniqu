import 'package:flutter/material.dart';
import '../account/demo_accounts.dart';
import 'VerificationCode.dart';
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const Color _background = Color(0xFFF4F7F0);
  static const Color _primary = Color(0xFF384638);
  static const Color _brandGreen = Color(0xFF21452D);
  static const Color _border = Color(0xFFD9E0D8);
  static const Color _hint = Color(0xFF68756F);
  static const Color _helper = Color(0xFF5B666B);
  static const Color _divider = Color(0xFFD2DBCD);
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
      setState(() => _error = 'كلمة المرور يجب أن تكون ٨ أحرف على الأقل وتتضمن رقمًا.');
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
      MaterialPageRoute(builder: (_) => VerificationCode(email: email, name: name, password: password)),
    );
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _hint,
        fontSize: 15,
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _primary, width: 1.5),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 14,
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w700,
      ),
    );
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

  static const TextStyle _inputStyle = TextStyle(
    color: Colors.black,
    fontSize: 15,
    fontFamily: 'Tajawal',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              // Header: logo + divider
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Uniqu',
                        style: TextStyle(
                          color: _brandGreen,
                          fontSize: 30,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(height: 1, color: _divider),
                  ],
                ),
              ),

              // Form (scrolls when the keyboard opens)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      _label('الاسم الكامل'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (_) => _clearError(),
                        style: _inputStyle,
                        decoration: _fieldDecoration('اسمك الثلاثي'),
                      ),
                      const SizedBox(height: 20),

                      // University email
                      _label('البريد الجامعي'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (_) => _clearError(),
                        style: _inputStyle,
                        decoration:
                            _fieldDecoration('بريدك الجامعي في جامعة أم القرى'),
                      ),
                      const SizedBox(height: 6),
                      _helperText('استخدم بريدك الإلكتروني الجامعي.'),
                      const SizedBox(height: 20),

                      // Password
                      _label('كلمة المرور'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        onChanged: (_) => _clearError(),
                        style: _inputStyle,
                        decoration: _fieldDecoration('أنشئ كلمة مرور قوية'),
                      ),
                      const SizedBox(height: 6),
                      _helperText('٨ أحرف على الأقل، تتضمن رقمًا.'),
                      const SizedBox(height: 20),

                      // Confirm password
                      _label('تأكيد كلمة المرور'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _confirmController,
                        obscureText: true,
                        onChanged: (_) => _clearError(),
                        style: _inputStyle,
                        decoration: _fieldDecoration('أعد إدخال كلمة المرور'),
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
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _sendCode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shadowColor: const Color(0x26212B1E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: const [
                              Text(
                                'إرسال رمز التحقق',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Icon(
                                  Icons.arrow_back,
                                  color: Colors.white,
                                  size: 22,
                                  textDirection: TextDirection.ltr,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}