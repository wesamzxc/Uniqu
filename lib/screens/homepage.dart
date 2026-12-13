import 'package:flutter/material.dart';

import '../account/account_layout.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) =>
      AccountLayout(menu: true, child: const PageHeading('سوق الطلاب'));
}
