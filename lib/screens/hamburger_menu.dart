import 'package:flutter/material.dart';

import '../account/account_layout.dart';

class HamburgerMenu extends StatelessWidget {
  const HamburgerMenu({super.key, this.sourceRoute});
  final String? sourceRoute;

  /// Opens the HamburgerMenu on top of the current screen. The route is not opaque,
  /// so the previous screen stays visible behind the dark overlay.
  static Future<void> show(BuildContext context) {
    final source = ModalRoute.of(context)?.settings.name;
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) => HamburgerMenu(sourceRoute: source),
      ),
    );
  }

  // Colors from the design
  static const Color _overlay = Color(0x5514241D);
  static const Color _panelBackground = Color(0xFFF4F7F0);
  static const Color _primaryGreen = Color(0xFF244834);
  static const Color _buttonBackground = Color(0xFFFFFEFB);
  static const Color _buttonBorder = Color(0xFFB8C8AD);
  static const Color _avatarBackground = Color(0xFFE8EDDF);
  static const Color _logoutBackground = Color(0xFFFAEAE7);
  static const Color _logoutBorder = Color(0xFFD9ACA2);
  static const Color _logoutText = Color(0xFFA33932);
  static const Color _buttonShadow = Color(0x18263F2E);

  void _onCloseHamburgerMenu(BuildContext context) {
    Navigator.of(context).maybePop();
  }

  void _open(BuildContext context, String route) {
    final navigator = Navigator.of(context);
    if (route == sourceRoute) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _overlay,
        body: Row(
          // In RTL the first child is on the right, like in the design.
          children: [
            _buildPanel(context),
            Expanded(
              // Tapping the dark area closes the HamburgerMenu.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _onCloseHamburgerMenu(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    return Container(
      width: 153,
      color: _panelBackground,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 55, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Uniqu',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        color: _primaryGreen,
                        fontSize: 20,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        height: 1.40,
                      ),
                    ),
                    const SizedBox(height: 39),
                    Center(
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: _avatarBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(width: 1, color: _buttonBorder),
                        ),
                        // TODO: The Figma icon came through empty. Replace with
                        // the icon (or the user's photo) from your design.
                        child: const Icon(
                          Icons.person_outline,
                          size: 24,
                          color: _primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 34),
                    _buildHamburgerMenuButton(
                      label: 'حسابي /\nالملف الشخصي',
                      onPressed: () => _open(context, profileRoute),
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'سوق الطلاب',
                      onPressed: null,
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'إعلاناتي',
                      onPressed: () => _open(context, listingsRoute),
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'عن Uniqu /\nالأسئلة الشائعة',
                      onPressed: () => _open(context, aboutRoute),
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'الشروط وسياسة\nالخصوصية',
                      onPressed: () => _open(context, privacyRoute),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              child: _buildHamburgerMenuButton(
                label: 'تسجيل الخروج',
                onPressed: () => confirmLogout(context),
                isLogout: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHamburgerMenuButton({
    required String label,
    required VoidCallback? onPressed,
    bool isLogout = false,
  }) {
    final Color background = isLogout ? _logoutBackground : _buttonBackground;
    final Color border = isLogout ? _logoutBorder : _buttonBorder;
    final Color textColor = isLogout ? _logoutText : _primaryGreen;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        boxShadow: const [
          BoxShadow(
            color: _buttonShadow,
            blurRadius: 3,
            offset: Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: textColor,
          elevation: 0,
          minimumSize: const Size.fromHeight(58),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          alignment: AlignmentDirectional.centerStart,
          side: BorderSide(width: 1, color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.start,
          style: TextStyle(
            color: textColor,
            fontSize: 13.50,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
            height: 1.41,
          ),
        ),
      ),
    );
  }
}
