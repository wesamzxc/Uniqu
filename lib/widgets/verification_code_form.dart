import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/appearance.dart';
import 'auth_page.dart';
import 'primary_action_button.dart';

class VerificationCodeForm extends StatefulWidget {
  const VerificationCodeForm({
    super.key,
    required this.email,
    required this.title,
    required this.confirmLabel,
    required this.errorMessage,
    required this.onVerify,
    this.titleSize = 30,
  });

  final String email;
  final String title;
  final String confirmLabel;
  final String errorMessage;
  final bool Function(String code) onVerify;
  final double titleSize;

  @override
  State<VerificationCodeForm> createState() => _VerificationCodeFormState();
}

class _VerificationCodeFormState extends State<VerificationCodeForm> {
  static const int _length = 4;

  final List<TextEditingController> _controllers = List.generate(
    _length,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    _length,
    (_) => FocusNode(),
  );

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

  void _verify() {
    final accepted = _code.length == _length && widget.onVerify(_code);
    setState(() => _hasError = !accepted);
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
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 22,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: context.colors.surface,
            contentPadding: EdgeInsets.zero,
            enabledBorder: _border(
              _hasError ? context.colors.error : context.colors.outline,
            ),
            focusedBorder: _border(
              _hasError
                  ? context.colors.error
                  : context.colors.primaryContainer,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      header: const AuthHeader(logoSize: 27),
      children: [
        const SizedBox(height: 28),
        Text(
          widget.title,
          style: TextStyle(
            color: context.heading,
            fontSize: widget.titleSize,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'أدخل الرمز المكوّن من 4 أرقام المرسل إلى بريدك الجامعي.',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 16,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w400,
          ),
        ),
        if (widget.email.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            widget.email,
            style: TextStyle(
              color: context.heading,
              fontSize: 15,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 40),
        Text(
          'رمز التحقق',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 14,
            fontFamily: 'UniquTajawal',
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
          Text(
            widget.errorMessage,
            style: TextStyle(
              color: context.colors.error,
              fontSize: 15,
              fontFamily: 'UniquTajawal',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 24),

        // Confirm button
        PrimaryActionButton(
          height: 50,
          onPressed: _verify,
          label: widget.confirmLabel,
          icon: Icons.check,
        ),
        const SizedBox(height: 12),

        // Resend link
        Center(
          child: TextButton(
            onPressed: _resend,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh, color: context.heading, size: 18),
                SizedBox(width: 6),
                Text(
                  'إعادة إرسال الرمز',
                  style: TextStyle(
                    color: context.heading,
                    fontSize: 16,
                    fontFamily: 'UniquTajawal',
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
    );
  }
}
