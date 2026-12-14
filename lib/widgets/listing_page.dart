import 'package:flutter/material.dart';

import '../core/appearance.dart';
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
      backgroundColor: context.canvasColor,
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
                      style: TextStyle(
                        color: context.heading,
                        fontSize: 29,
                        fontFamily: 'UniquTajawal',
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

void showListingFeedback(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.colors.primaryContainer,
        duration: const Duration(seconds: 2),
        content: Text(
          message,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'UniquTajawal',
          ),
        ),
      ),
    );
}
