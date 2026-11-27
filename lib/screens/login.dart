import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _pin = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _submit() {
    final typed = parseInt(_pin.text).toString();
    final ok = store.login(typed);
    if (!ok) {
      setState(() => _error = 'الرمز غير صحيح');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.local_shipping_outlined,
                    size: 56, color: kGreen),
                const SizedBox(height: 12),
                const Text('المبيعات الميدانية',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Cash Van و Pre-Sales',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: kMuted)),
                const SizedBox(height: 28),
                const Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('المندوب',
                          style: TextStyle(fontSize: 12, color: kMuted)),
                      SizedBox(height: 2),
                      Text('${AppStore.repName} · ${AppStore.vanCode}',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pin,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, letterSpacing: 6),
                  decoration: InputDecoration(
                    labelText: 'رمز الدخول',
                    errorText: _error,
                  ),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _submit, child: const Text('دخول')),
                const SizedBox(height: 16),
                const Notice('نسخة تجريبية ببيانات وهمية. رمز الدخول: 1234',
                    warn: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
