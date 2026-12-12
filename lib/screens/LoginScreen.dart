import 'package:flutter/material.dart';
import '../widgets/password_field.dart';
import '../account/demo_accounts.dart';
import '../account/account_layout.dart';
import 'RegisterScreen.dart';
import 'ForgetPassword.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _UniquState();
}

class _UniquState extends State<LoginScreen> {
  static const Color _background = Color(0xFFF4F7F0);
  static const Color _primary = Color(0xFF384638);
  static const Color _brandGreen = Color(0xFF21452D);
  static const Color _border = Color(0xFFD9E0D8);
  static const Color _hint = Color(0xFF68756F);
  static const Color _divider = Color(0xFFD2DBCD);
  static const Color _errorColor = Color(0xFFB3261E);

  static const String _errorMessage = 'تأكد من البريد وكلمة المرور ثم حاول مجددًا';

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
                      _label('البريد الجامعي'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (_) => _clearError(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 15,
                          fontFamily: 'Tajawal',
                        ),
                        decoration:
                            _fieldDecoration('بريدك الجامعي في جامعة أم القرى'),
                      ),
                      const SizedBox(height: 24),
                      _label('كلمة المرور'),
                      const SizedBox(height: 8),
                      PasswordField(
                        controller: _passwordController,
                        onChanged: (_) => _clearError(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 15,
                          fontFamily: 'Tajawal',
                        ),
                        decoration: _fieldDecoration('أدخل كلمة المرور'),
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
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _login,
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
                                'تسجيل الدخول',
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
                      const SizedBox(height: 28),
                      Center(child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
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
                      )),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Footer
              const Padding(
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
            ],
          ),
        ),
      ),
    );
  }
}
