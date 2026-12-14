import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';

/// Demo sign-in: three sample accounts, one per role. No password.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  IconData _icon(String role) {
    if (role == 'van') return Icons.local_shipping_outlined;
    if (role == 'presales') return Icons.assignment_outlined;
    return Icons.warehouse_outlined;
  }

  String _hint(String role) {
    if (role == 'van') {
      return 'يطلب البضاعة من المخزن، يبيع من السيارة ويحصّل الديون';
    }
    if (role == 'presales') {
      return 'يزور الزبائن، يسجّل الطلبات المسبقة ويحصّل الديون';
    }
    return 'يجهّز طلبات تحميل السيارات والطلبات المسبقة ويسلّمها';
  }

  Widget _account(DemoUser u) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: kBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => store.loginAs(u.id),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: kCreamBg,
                  child: Icon(_icon(u.role), color: kPrimaryDark),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.van.isEmpty ? u.name : '${u.name} · ${u.van}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(u.roleLabel,
                          style: const TextStyle(
                              fontSize: 13,
                              color: kPrimaryDark,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(_hint(u.role),
                          style: const TextStyle(
                              fontSize: 12, color: kMuted, height: 1.5)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: kMuted),
              ],
            ),
          ),
        ),
      ),
    );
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
                const Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: kPrimary,
                    child: Icon(Icons.local_shipping_outlined,
                        size: 40, color: kCream),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Vanto',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: kPrimary,
                        letterSpacing: 1)),
                const SizedBox(height: 4),
                const Text('Cash Van و Pre-Sales',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: kMuted)),
                const SizedBox(height: 24),
                const Text('دخول تجريبي — اختر الحساب',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                for (final u in AppStore.users) _account(u),
                const SizedBox(height: 6),
                const Notice(
                    'نسخة تجريبية ببيانات وهمية محفوظة على الهاتف. بدّل بين الحسابات من القائمة أعلى الشاشة الرئيسية لتجربة الدورة كاملة.',
                    warn: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
