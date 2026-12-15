import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../models/listing_input.dart';

class CompactSelector extends StatelessWidget {
  const CompactSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.child,
    required this.tooltip,
    this.onOpenChanged,
    this.branch = false,
  });
  final ValueChanged<bool>? onOpenChanged;
  final Iterable<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;
  final Widget child;
  final String tooltip;
  final bool branch;

  static const _icons = {
    'الكتب': Icons.menu_book_outlined,
    'المستلزمات': Icons.edit_outlined,
    'الأجهزة': Icons.devices_outlined,
    'السكن': Icons.home_outlined,
    'المقتنيات': Icons.backpack_outlined,
    'أخرى': Icons.grid_view_rounded,
  };
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: tooltip,
    onOpened: () {
      FocusScope.of(context).unfocus();
      onOpenChanged?.call(true);
    },
    onCanceled: () => onOpenChanged?.call(false),
    onSelected: (value) {
      onOpenChanged?.call(false);
      onSelected(value);
    },
    position: PopupMenuPosition.under,
    offset: const Offset(0, 4),
    constraints: BoxConstraints.tightFor(
      width: MediaQuery.textScalerOf(context).scale(132).clamp(132.0, 204.0),
    ),
    color: context.colors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 5,
    shadowColor: Colors.black38,
    menuPadding: const EdgeInsets.symmetric(vertical: 5),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: context.colors.outline, width: .7),
    ),
    itemBuilder: (_) => [for (final option in options) _item(context, option)],
    child: child,
  );

  PopupMenuItem<String> _item(BuildContext context, String label) {
    final active = selected == label;
    final ink = context.dark && !active
        ? Colors.white
        : const Color(0xff141414);
    return PopupMenuItem<String>(
      value: label,
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Semantics(
        selected: active,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: active ? const Color(0xff95B88B) : null,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              Icon(
                branch ? Icons.location_on_outlined : _icons[label],
                size: 16,
                color: ink,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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

class ListingSelector extends StatelessWidget {
  const ListingSelector({
    super.key,
    required this.value,
    required this.onSelected,
    this.branch = false,
  });
  final bool branch;
  final String? value;
  final ValueChanged<String> onSelected;
  @override
  Widget build(BuildContext context) {
    final label = branch ? 'الفرع' : 'الفئة';
    return CompactSelector(
      branch: branch,
      tooltip: 'اختيار $label',
      options: branch ? campusBranches.values : listingCategories.values,
      selected: value,
      onSelected: onSelected,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.colors.outline),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: context.heading,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                value ?? 'اختر $label',
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 18, color: context.heading),
          ],
        ),
      ),
    );
  }
}
