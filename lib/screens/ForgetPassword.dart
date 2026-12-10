import 'package:flutter/material.dart';
import 'VerificationCodeForPassword.dart';
class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  static const Color _background = Color(0xFFF4F7F0);
  static const Color _primary = Color(0xFF384638);
  static const Color _brandGreen = Color(0xFF274833);
  static const Color _subtitle = Color(0xFF586656);
  static const Color _divider = Color(0xFFD2DBCD);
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
                          fontSize: 25,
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

              // Content (scrolls when the keyboard opens)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                            borderSide:
                                const BorderSide(color: _primary, width: 1.5),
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
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _sendRecoveryCode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shadowColor: const Color(0x26212B1E),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'إرسال رمز الاستعادة',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 20,
                                textDirection: TextDirection.ltr,
                              ),
                            ],
                          ),
                        ),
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