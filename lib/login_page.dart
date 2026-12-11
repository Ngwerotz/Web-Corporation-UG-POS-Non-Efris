import "package:flutter/material.dart";

import "till_store.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.store});

  final TillStore store;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final ok = widget.store.signIn(_username.text, _password.text);
    setState(() => _error = ok ? null : "That username or password is not recognised.");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.86),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset("assets/wordmark.png", height: 54),
                      const SizedBox(height: 18),
                      const Text("Open the till", textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF4F95D0))),
                      const SizedBox(height: 8),
                      const Text(
                        "This till works on the POS machine. Receipts stay on this device and are not an EFRIS document.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF201A1A), height: 1.4),
                      ),
                      const SizedBox(height: 22),
                      TextField(
                        controller: _username,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: "Username", border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _password,
                        obscureText: true,
                        onSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: const TextStyle(color: Color(0xFFD80100))),
                      ],
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD80100), minimumSize: const Size.fromHeight(52)),
                        child: const Text("Sign in"),
                      ),
                      const SizedBox(height: 14),
                      const Text("cashier / 1234    manager / 2468", textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF6B625E), fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
