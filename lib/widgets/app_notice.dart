import 'dart:async';

import 'package:flutter/material.dart';

import '../core/appearance.dart';

enum NoticeKind { success, info, error }

final _active = Expando<OverlayEntry>();

void showNotice(
  BuildContext context,
  String message, {
  NoticeKind kind = NoticeKind.success,
}) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isCurrent) return;
  final overlay = Overlay.of(context);
  final old = _active[overlay];
  old?.remove();
  old?.dispose();
  late final OverlayEntry entry;
  void dismiss() {
    if (_active[overlay] != entry) return;
    _active[overlay] = null;
    entry.remove();
    entry.dispose();
  }

  entry = OverlayEntry(builder: (_) => _Notice(route, message, kind, dismiss));
  _active[overlay] = entry;
  overlay.insert(entry);
}

class _Notice extends StatefulWidget {
  const _Notice(this.route, this.message, this.kind, this.dismiss);
  final ModalRoute<dynamic> route;
  final String message;
  final NoticeKind kind;
  final VoidCallback dismiss;

  @override
  State<_Notice> createState() => _NoticeState();
}

class _NoticeState extends State<_Notice> {
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(
      Duration(seconds: widget.kind == NoticeKind.success ? 2 : 4),
      widget.dismiss,
    );
    widget.route.animation?.addStatusListener(_onNavigation);
    widget.route.secondaryAnimation?.addStatusListener(_onNavigation);
  }

  void _onNavigation(AnimationStatus status) {
    if (!widget.route.isCurrent || status == AnimationStatus.reverse) {
      widget.dismiss();
    }
  }

  @override
  void dispose() {
    timer.cancel();
    widget.route.animation?.removeStatusListener(_onNavigation);
    widget.route.secondaryAnimation?.removeStatusListener(_onNavigation);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = switch (widget.kind) {
      NoticeKind.success => Icons.check_circle_rounded,
      NoticeKind.info => Icons.info_rounded,
      NoticeKind.error => Icons.error_rounded,
    };
    return Positioned(
      left: 16,
      right: 16,
      bottom:
          MediaQuery.viewInsetsOf(context).bottom +
          MediaQuery.paddingOf(context).bottom +
          94,
      child: IgnorePointer(
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: colors.surface,
              elevation: 5,
              shadowColor: Colors.black38,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.ltr,
                  children: [
                    Icon(
                      icon,
                      size: 19,
                      color: widget.kind == NoticeKind.error
                          ? colors.error
                          : colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.message,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
