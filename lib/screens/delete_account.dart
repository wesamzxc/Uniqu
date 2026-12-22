import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../core/app_routes.dart';
import '../data/marketplace_backend.dart';
import '../widgets/auth_page.dart';
import '../widgets/field_error.dart';
import '../widgets/password_field.dart';

class DeleteAccount extends StatefulWidget {
  const DeleteAccount({super.key});

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  final _passwordController = TextEditingController();

  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onDeletePressed() async {
    if (_busy) return;
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _error = 'أدخل كلمة المرور للمتابعة');
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    final backend = BackendScope.of(context);
    try {
      await backend.reauthenticate(password);
      if (!mounted) return;
      final confirmed = await _showConfirmDialog();
      if (confirmed != true || !mounted) return;
      await backend.deleteAccount();
      if (mounted) accountHome(context);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(
        () => _error =
            const {'wrong-password', 'invalid-credential'}.contains(error.code)
            ? 'كلمة المرور خاطئة'
            : 'تعذّر حذف الحساب. حاول مجددًا.',
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'تعذّر إكمال حذف الحساب. حاول مجددًا.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.colors.outline),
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
                  Text(
                    'هل أنت متأكد من حذف حسابك؟',
                    style: TextStyle(
                      color: context.heading,
                      fontSize: 21,
                      fontFamily: 'UniquTajawal',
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
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              backgroundColor: context.colors.surface,
                              side: BorderSide(color: context.colors.outline),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: Text(
                              'إلغاء',
                              style: TextStyle(
                                color: context.heading,
                                fontSize: 16,
                                fontFamily: 'UniquTajawal',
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
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              backgroundColor: const Color(0xFFA33931),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'متابعة',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'UniquTajawal',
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
    return AuthPage(
      children: [
        const SizedBox(height: 32),
        Text(
          'تأكيد حذف الحساب',
          style: TextStyle(
            color: context.heading,
            fontSize: 29,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'للمتابعة، أدخل كلمة مرور حسابك الحالية.',
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 17,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'كلمة المرور الحالية',
          style: TextStyle(
            color: context.heading,
            fontSize: 16,
            fontFamily: 'UniquTajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        PasswordField(
          controller: _passwordController,
          onChanged: (_) => _clearError(),
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 16,
            fontFamily: 'UniquTajawal',
          ),
          decoration: InputDecoration(
            hintText: 'أدخل كلمة المرور',
            hintStyle: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 16,
              fontFamily: 'UniquTajawal',
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: context.colors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _error != null
                    ? context.colors.error
                    : context.colors.outline,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _error != null ? context.colors.error : context.heading,
                width: 1.5,
              ),
            ),
          ),
        ),

        // Error message under the field
        if (_error != null) ...[
          const SizedBox(height: 8),
          FieldError(_error!, size: 14),
        ],
        const SizedBox(height: 24),

        // Warning box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.errorContainer,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: context.colors.error.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: context.colors.error,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'حذف نهائي',
                    style: TextStyle(
                      color: context.colors.error,
                      fontSize: 17,
                      fontFamily: 'UniquTajawal',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'سيُحذف حسابك نهائيًا، ولن تتمكن من استرداده.',
                style: TextStyle(
                  color: context.colors.error,
                  fontSize: 16,
                  fontFamily: 'UniquTajawal',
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
          child: ElevatedButton.icon(
            onPressed: _busy ? null : _onDeletePressed,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              backgroundColor: const Color(0xFFA33931),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFA33931)
                  .withValues(alpha: 0.6),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text(
              'حذف حسابي نهائيًا',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontFamily: 'UniquTajawal',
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
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              backgroundColor: context.colors.surface,
              side: BorderSide(color: context.colors.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: Text(
              'إلغاء',
              style: TextStyle(
                color: context.heading,
                fontSize: 16,
                fontFamily: 'UniquTajawal',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
