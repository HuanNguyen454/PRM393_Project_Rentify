import 'package:flutter/material.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khoi phuc mat khau')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Repository da ket noi forgot-password va reset-password. Team se bo sung form OTP tai day.',
        ),
      ),
    );
  }
}
