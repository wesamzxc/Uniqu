import 'package:flutter/material.dart';
import 'package:uniqu/widgets/login_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    var homePageAppBar = AppBar(
      title: const Text("Register/login page"),
      backgroundColor: Color(0xFF30A130),
      centerTitle: true,
      leading: const Icon(Icons.list),
    );

    return Scaffold(
      appBar: homePageAppBar,

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [LoginCard()],
        ),
      ),
    );
  }
}
