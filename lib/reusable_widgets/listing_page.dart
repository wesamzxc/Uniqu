import 'package:flutter/material.dart';

import 'listing_header.dart';

class ListingPage extends StatelessWidget {
  const ListingPage({
    super.key,
    this.header = const ListingHeader(),
    required this.title,
    required this.padding,
    required this.children,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
    this.footer,
  });

  final ListingHeader header;
  final String title;
  final EdgeInsetsGeometry padding;
  final List<Widget> children;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: const Color(0xFFF4F7F0),
      body: SafeArea(
        child: Column(
          children: [
            header,
            const ListingHeaderDivider(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: keyboardDismissBehavior,
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        color: Color(0xFF274833),
                        fontSize: 29,
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    ),
  );
}
