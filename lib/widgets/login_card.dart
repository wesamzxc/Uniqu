import 'package:flutter/material.dart';

import '../core/appearance.dart';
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
            color: context.colors.surface,
            border: Border.all(color: context.colors.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Register/Login"),
              SizedBox(height: 24),
              TextField(decoration: InputDecoration(labelText: "UQU Email")),
              SizedBox(height: 24),
              PasswordField(
                decoration: InputDecoration(
                  labelText: "Password",
                  suffixIconColor: context.heading,
                ),
              ),

              SizedBox(height: 24),
              TextButton(
                onPressed: () {
                  debugPrint("[INFO]: >>BUTTON DOES NOTHING<<");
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
