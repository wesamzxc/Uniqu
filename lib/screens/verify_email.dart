import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../data/marketplace_backend.dart';
import '../widgets/account_layout.dart';

class VerifyEmail extends StatefulWidget {
  const VerifyEmail({super.key, this.sendOnOpen = false});

  final bool sendOnOpen;

  @override
  State<VerifyEmail> createState() => _VerifyEmailState();
}

class _VerifyEmailState extends State<VerifyEmail> {
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    if (widget.sendOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _run(_send);
      });
    }
  }

  Future<void> _run(Future<void> Function(MarketplaceBackend) action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action(BackendScope.of(context));
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'تعذّر إكمال العملية. حاول مجددًا بعد قليل.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send(MarketplaceBackend backend) async {
    try {
      await backend.sendVerification();
      if (mounted) {
        setState(
          () => _message =
              'تم إرسال طلب التحقق. راجع الوارد والبريد غير المرغوب فيه.',
        );
      }
    } on FirebaseAuthException catch (error) {
      debugPrint('Verification email failed: ${error.code}');
      if (!mounted) return;
      setState(
        () => _message = switch (error.code) {
          'too-many-requests' =>
            'تم طلب الرابط مرات كثيرة. انتظر قليلًا قبل إعادة الإرسال.',
          'network-request-failed' =>
            'تعذّر الاتصال. تحقق من الإنترنت وأعد الإرسال.',
          _ => 'تعذّر إرسال رابط التحقق (${error.code}). حاول مجددًا.',
        },
      );
    }
  }

  Future<void> _check(MarketplaceBackend backend) async {
    final verified = await backend.checkVerification();
    if (!mounted) return;
    if (verified) {
      accountHome(context);
    } else {
      setState(
        () => _message = 'افتح رابط التحقق في بريدك أولًا، ثم حاول مجددًا.',
      );
    }
  }

  Future<void> _signOut(MarketplaceBackend backend) async {
    await backend.signOut();
    if (mounted) accountHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final account = BackendScope.of(context).account;
    return AccountLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading(
            'تحقّق من بريدك الإلكتروني',
            subtitle:
                'افتح رابط التحقق في بريد ${account?.email ?? ''}، ثم عُد إلى التطبيق. إذا لم تجد الرسالة في الوارد، فتحقّق من مجلد البريد غير المرغوب فيه (Junk).',
          ),
          const SizedBox(height: 24),
          if (_message != null) Text(_message!, textAlign: TextAlign.center),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else ...[
            AccountButton(
              'تحقّقت من بريدي',
              () => _run(_check),
              icon: Icons.mark_email_read_outlined,
            ),
            TextButton.icon(
              onPressed: () => _run(_send),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('إعادة إرسال الرابط'),
            ),
            TextButton.icon(
              onPressed: () => _run(_signOut),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ],
      ),
    );
  }
}
