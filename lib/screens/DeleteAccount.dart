import 'package:flutter/material.dart';

class DeleteAccount extends StatefulWidget {
  const DeleteAccount({super.key});

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  static const Color _background = Color(0xFFF4F7F0);
  static const Color _brandGreen = Color(0xFF244834);
  static const Color _subtitle = Color(0xFF536454);
  static const Color _divider = Color(0xFFD2DBCD);
  static const Color _fieldFill = Color(0xFFFFFDF8);
  static const Color _fieldBorder = Color(0xFFB8C8AD);
  static const Color _cardFill = Color(0xFFFFFEFB);
  static const Color _danger = Color(0xFFA33930);
  static const Color _warningFill = Color(0xFFFAECE7);
  static const Color _warningBorder = Color(0xFFEAC8BD);
  static const Color _warningText = Color(0xFF733A32);

  final _passwordController = TextEditingController();

  String? _error;
  bool _obscure = true;
  bool _busy = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Backend (to be connected later)
  // ---------------------------------------------------------------------------

  /// Checks that [password] is the current account's password.
  Future<bool> _isPasswordCorrect(String password) async {
    // TODO: check the password with your backend and return the result.
    //
    // Example if you use Firebase Auth:
    //   final user = FirebaseAuth.instance.currentUser!;
    //   final credential = EmailAuthProvider.credential(
    //     email: user.email!,
    //     password: password,
    //   );
    //   try {
    //     await user.reauthenticateWithCredential(credential);
    //     return true;
    //   } on FirebaseAuthException {
    //     return false;
    //   }
    //
    // NOTE: this returns true for now so you can test the dialog.
    // Replace it before you release the app.
    return true;
  }

  /// Deletes the account and signs the user out.
  Future<void> _deleteAccountAndSignOut() async {
    // TODO: delete the user's data and account, then sign out.
    //
    // Example if you use Firebase Auth:
    //   await FirebaseAuth.instance.currentUser!.delete();
    //   await FirebaseAuth.instance.signOut();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _onDeletePressed() async {
    final password = _passwordController.text;

    // Empty field
    if (password.isEmpty) {
      setState(() => _error = 'أدخل كلمة المرور للمتابعة');
      return;
    }

    setState(() {
      _error = null;
      _busy = true;
    });

    final correct = await _isPasswordCorrect(password);
    if (!mounted) return;

    // Wrong password
    if (!correct) {
      setState(() {
        _busy = false;
        _error = 'كلمة المرور خاطئة';
      });
      return;
    }

    setState(() => _busy = false);

    // Password is correct: show the confirmation dialog
    final confirmed = await _showConfirmDialog();
    if (confirmed != true || !mounted) return;

    await _deleteAccountAndSignOut();
    if (!mounted) return;

    // Back to the login screen.
    // TODO: use this instead to clear every screen from the history:
    //   Navigator.of(context).pushAndRemoveUntil(
    //     MaterialPageRoute(builder: (_) => const LoginScreen()),
    //     (route) => false,
    //   );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<bool?> _showConfirmDialog() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 332),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              decoration: BoxDecoration(
                color: _cardFill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _fieldBorder),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3818291E),
                    blurRadius: 28,
                    offset: Offset(0, 9),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'هل أنت متأكد من حذف حسابك؟',
                    style: TextStyle(
                      color: _brandGreen,
                      fontSize: 21,
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      // Cancel
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: _cardFill,
                              side: const BorderSide(color: _fieldBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            child: const Text(
                              'إلغاء',
                              style: TextStyle(
                                color: _brandGreen,
                                fontSize: 16,
                                fontFamily: 'Tajawal',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Continue (delete the account)
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _danger,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            child: const Text(
                              'متابعة',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Tajawal',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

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
                      const SizedBox(height: 32),
                      const Text(
                        'تأكيد حذف الحساب',
                        style: TextStyle(
                          color: _brandGreen,
                          fontSize: 29,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'للمتابعة، أدخل كلمة مرور حسابك الحالية.',
                        style: TextStyle(
                          color: _subtitle,
                          fontSize: 17,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'كلمة المرور الحالية',
                        style: TextStyle(
                          color: _brandGreen,
                          fontSize: 16,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        onChanged: (_) => _clearError(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Tajawal',
                        ),
                        decoration: InputDecoration(
                          hintText: 'أدخل كلمة المرور',
                          hintStyle: const TextStyle(
                            color: _subtitle,
                            fontSize: 16,
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w400,
                          ),
                          filled: true,
                          fillColor: _fieldFill,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: _subtitle,
                              size: 20,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _error != null ? _danger : _fieldBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _error != null ? _danger : _brandGreen,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      // Error message under the field
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: const TextStyle(
                            color: _danger,
                            fontSize: 14,
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),

                      // Warning box
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _warningFill,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _warningBorder),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: _danger,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'حذف نهائي',
                                  style: TextStyle(
                                    color: _danger,
                                    fontSize: 17,
                                    fontFamily: 'Tajawal',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              'سيُحذف حسابك نهائيًا، ولن تتمكن من استرداده.',
                              style: TextStyle(
                                color: _warningText,
                                fontSize: 16,
                                fontFamily: 'Tajawal',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Delete button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _busy ? null : _onDeletePressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _danger,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                _danger.withOpacity(0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'حذف حسابي نهائيًا',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontFamily: 'Tajawal',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Cancel button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _cardFill,
                            side: const BorderSide(color: _fieldBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: const Text(
                            'إلغاء',
                            style: TextStyle(
                              color: _brandGreen,
                              fontSize: 16,
                              fontFamily: 'Tajawal',
                              fontWeight: FontWeight.w700,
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