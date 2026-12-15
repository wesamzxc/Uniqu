import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/appearance.dart';
import 'appearance_controls.dart';
import 'logout_dialog.dart';

class HamburgerMenu extends StatelessWidget {
  const HamburgerMenu._(this.currentRoute);
  final String? currentRoute;

  static Future<void> show(BuildContext anchor) {
    FocusScope.of(anchor).unfocus();
    final route = ModalRoute.of(anchor)?.settings.name;
    return showGeneralDialog<void>(
      context: anchor,
      barrierDismissible: true,
      barrierLabel: 'إغلاق القائمة',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 130),
      pageBuilder: (context, _, _) => LayoutBuilder(
        builder: (context, constraints) {
          if (!anchor.mounted) return const SizedBox.shrink();
          final box = anchor.findRenderObject() as RenderBox;
          final corner = box.localToGlobal(box.size.bottomRight(Offset.zero));
          final width = math.min(165.0, constraints.maxWidth / 2);
          final top = corner.dy + 4;
          final right = (constraints.maxWidth - corner.dx).clamp(
            4.0,
            constraints.maxWidth - width,
          );
          final available =
              constraints.maxHeight -
              top -
              MediaQuery.paddingOf(context).bottom;
          return Stack(
            children: [
              Positioned(
                top: top,
                right: right,
                width: width,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: math.max(
                      0,
                      math.min(available, constraints.maxHeight / 3),
                    ),
                  ),
                  child: HamburgerMenu._(route),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _navigate(BuildContext context, String route) {
    final navigator = Navigator.of(context);
    if (route == currentRoute) {
      navigator.pop();
    } else {
      navigator.pushNamedAndRemoveUntil(route, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rowHeight = ((MediaQuery.sizeOf(context).height / 3 - 56) / 6).clamp(
      24.0,
      34.0,
    );
    Widget action(IconData icon, String label, [String? route]) {
      final color = route == null ? context.colors.error : context.heading;
      return Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (route == null) {
              confirmLogout(context);
            } else {
              _navigate(context, route);
            }
          },
          child: SizedBox(
            height: rowHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 7),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final line = Divider(
      height: 7,
      thickness: 0.6,
      color: context.colors.outline,
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: context.dark ? context.colors.surface : const Color(0xFFFFFEFA),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black38,
        elevation: 6,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.colors.outline, width: 0.6),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 30, child: AppearanceSelector()),
              line,
              action(Icons.person_outline_rounded, 'حسابي', profileRoute),
              action(Icons.storefront_outlined, 'سوق الطلاب', marketRoute),
              action(Icons.sell_outlined, 'إعلاناتي', myListingsRoute),
              action(Icons.info_outline_rounded, 'عن التطبيق', aboutRoute),
              action(Icons.shield_outlined, 'الشروط والخصوصية', privacyRoute),
              line,
              action(Icons.logout_rounded, 'تسجيل الخروج'),
            ],
          ),
        ),
      ),
    );
  }
}
