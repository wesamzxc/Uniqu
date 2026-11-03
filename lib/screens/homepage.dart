import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Make AppBar buttons actually usable
    var homePageAppBar = AppBar(
      title: const Text("Register/login page"),
      backgroundColor: Colors.green,
      centerTitle: true,
      leading: const Icon(Icons.list),
    );

    var loginContainer = Container(
      width: 500,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      // TODO: Implement the login container card fully
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Text("TODO: Make login page")],
        ),
      ),
    );

    return Scaffold(
      appBar: homePageAppBar,

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [loginContainer],
        ),
      ),
    );
  }
}
