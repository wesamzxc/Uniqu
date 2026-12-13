import 'package:flutter/material.dart';

import 'my_listings.dart';

class HamburgerMenu extends StatelessWidget {
  const HamburgerMenu({super.key});

  /// Opens the HamburgerMenu on top of the current screen. The route is not opaque,
  /// so the previous screen stays visible behind the dark overlay.
  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) => const HamburgerMenu(),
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

  void _onProfilePressed(BuildContext context) {
    // TODO: Navigate to the "My account / Profile" screen once it exists.
  }

  void _onMarketPressed(BuildContext context) {
    // TODO: Navigate to the "Students market" screen once it exists.
  }

  void _onMyListingsPressed(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MyListings()),
  );
}

  void _onAboutPressed(BuildContext context) {
    // TODO: Navigate to the "About Uniqu / FAQ" screen once it exists.
  }

  void _onTermsPressed(BuildContext context) {
    // TODO: Navigate to the "Terms and privacy policy" screen once it exists.
  }

  Future<void> _onLogoutPressed(BuildContext context) async {
    await _signOutOnBackend();
    // TODO: Navigate to the login screen once it exists (and clear the
    // navigation history so the user can't go back).
  }

  /// TODO: Connect this to your backend (sign the user out).
  Future<void> _signOutOnBackend() async {
    // TODO: Call your backend / auth service to log the user out.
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
                      onPressed: () => _onProfilePressed(context),
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'سوق الطلاب',
                      onPressed: () => _onMarketPressed(context),
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'إعلاناتي',
                      onPressed: () => _onMyListingsPressed(context),
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'عن Uniqu /\nالأسئلة الشائعة',
                      onPressed: () => _onAboutPressed(context),
                    ),
                    const SizedBox(height: 10),
                    _buildHamburgerMenuButton(
                      label: 'الشروط وسياسة\nالخصوصية',
                      onPressed: () => _onTermsPressed(context),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              child: _buildHamburgerMenuButton(
                label: 'تسجيل الخروج',
                onPressed: () => _onLogoutPressed(context),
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
    required VoidCallback onPressed,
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