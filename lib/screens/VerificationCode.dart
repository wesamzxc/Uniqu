import 'package:flutter/material.dart';
import '../account/demo_accounts.dart';
import '../account/account_layout.dart';
import 'package:flutter/services.dart';

class VerificationCode extends StatefulWidget {
  const VerificationCode({super.key, this.email = '', this.name = '', this.password = ''});

  /// The university email the code was sent to (shown under the subtitle).
  final String email;
  final String name;
  final String password;

  @override
  State<VerificationCode> createState() => _VerificationCodeState();
}

class _VerificationCodeState extends State<VerificationCode> {
  static const int _length = 4;

  static const Color _background = Color(0xFFF4F7F0);
  static const Color _primary = Color(0xFF384638);
  static const Color _brandGreen = Color(0xFF244834);
  static const Color _subtitle = Color(0xFF536454);
  static const Color _divider = Color(0xFFD2DBCD);
  static const Color _boxFill = Color(0xFFFEFFFC);
  static const Color _boxBorder = Color(0xFFBECDB9);
  static const Color _errorColor = Color(0xFFB3261E);
  static const Color _resendColor = Color(0xFF30412F);

  static const String _errorMessage = 'رمز التحقق خاطئ';

  final List<TextEditingController> _controllers =
      List.generate(_length, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(_length, (_) => FocusNode());

  bool _hasError = false;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    // Empty or incomplete code: same error message
    if (_code.length < _length) {
      setState(() => _hasError = true);
      return;
    }

    setState(() => _hasError = false);

    if (_code != DemoAccounts.code || widget.password.isEmpty || DemoAccounts.find(widget.email) != null) {
      setState(() => _hasError = true);
      return;
    }
    final student = DemoStudent(widget.email.trim(), widget.name, widget.password);
    DemoAccounts.students[student.email.toLowerCase()] = student;
    DemoAccounts.current = student;
    accountHome(context);
  }

  void _resend() {
    for (final c in _controllers) {
      c.clear();
    }
    setState(() => _hasError = false);
    _focusNodes.first.requestFocus();

    // TODO: ask your backend to send a new code.
  }

  void _onChanged(int index, String value) {
    if (_hasError) setState(() => _hasError = false);

    // Move to the next box after typing a digit
    if (value.isNotEmpty && index < _length - 1) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _codeBox(int index) {
    return SizedBox(
      width: 54,
      height: 54,
      child: Focus(
        // Backspace on an empty box goes back to the previous box
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _controllers[index].text.isEmpty &&
              index > 0) {
            _controllers[index - 1].clear();
            _focusNodes[index - 1].requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(1),
          ],
          onChanged: (value) => _onChanged(index, value),
          style: const TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: _boxFill,
            contentPadding: EdgeInsets.zero,
            enabledBorder: _border(_hasError ? _errorColor : _boxBorder),
            focusedBorder:
                _border(_hasError ? _errorColor : _primary, width: 1.5),
          ),
        ),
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
                          fontSize: 27,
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
                      const SizedBox(height: 28),
                      const Text(
                        'تحقّق من بريدك',
                        style: TextStyle(
                          color: _brandGreen,
                          fontSize: 30,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'أدخل الرمز المكوّن من ٤ أرقام المرسل إلى بريدك الجامعي.',
                        style: TextStyle(
                          color: _subtitle,
                          fontSize: 16,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (widget.email.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.email,
                          style: const TextStyle(
                            color: _brandGreen,
                            fontSize: 15,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
                      const Text(
                        'رمز التحقق',
                        style: TextStyle(
                          color: _subtitle,
                          fontSize: 14,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // The 4 code boxes (digits are typed left to right)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 0; i < _length; i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              _codeBox(i),
                            ],
                          ],
                        ),
                      ),

                      // Error message under the boxes
                      if (_hasError) ...[
                        const SizedBox(height: 12),
                        const Text(
                          _errorMessage,
                          style: TextStyle(
                            color: _errorColor,
                            fontSize: 15,
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),

                      // Confirm button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _verify,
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
                                'تأكيد ودخول',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.check, color: Colors.white, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Resend link
                      Center(
                        child: TextButton(
                          onPressed: _resend,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.refresh,
                                  color: _resendColor, size: 18),
                              SizedBox(width: 6),
                              Text(
                                'إعادة إرسال الرمز',
                                style: TextStyle(
                                  color: _resendColor,
                                  fontSize: 16,
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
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