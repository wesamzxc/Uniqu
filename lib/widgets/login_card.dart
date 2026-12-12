import 'package:flutter/material.dart';

import 'password_field.dart';

class LoginCard extends StatelessWidget {
  const LoginCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF3F3F3F),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Register/Login"),
              SizedBox(height: 24),
              TextField(decoration: InputDecoration(labelText: "UQU Email")),
              SizedBox(height: 24),
              const PasswordField(
                decoration: InputDecoration(
                  labelText: "Password",
                  suffixIconColor: Colors.white70,
                ),
              ),

              SizedBox(height: 24),
              TextButton(
                onPressed: () {
                  print("[INFO]: >>BUTTON DOES NOTHING<<");
                },
                child: Text("Submit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
