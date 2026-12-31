import 'package:flutter/material.dart';

class LoginPlaceholderScreen extends StatelessWidget {
  const LoginPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: const Center(child: Text('Halaman Masuk (Tahap 3)')),
    );
  }
}

class RegisterPlaceholderScreen extends StatelessWidget {
  const RegisterPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: const Center(child: Text('Halaman Daftar (Tahap 3)')),
    );
  }
}

class VerifyEmailPlaceholderScreen extends StatelessWidget {
  const VerifyEmailPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Email')),
      body: const Center(child: Text('Halaman Verifikasi Email (Tahap 3)')),
    );
  }
}

class ForgotPasswordPlaceholderScreen extends StatelessWidget {
  const ForgotPasswordPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Password')),
      body: const Center(child: Text('Halaman Lupa Password (Tahap 3)')),
    );
  }
}

class ProfilePlaceholderScreen extends StatelessWidget {
  const ProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Bengkel')),
      body: const Center(child: Text('Halaman Profil Bengkel (Tahap 3)')),
    );
  }
}
