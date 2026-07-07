import 'package:flutter/material.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dang ky')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Man hinh dang ky OTP da co repository ket noi api/auth/register. Team se bo sung form chi tiet tai day.',
        ),
      ),
    );
  }
}
