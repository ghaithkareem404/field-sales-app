import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

/// Collects cash against a customer's outstanding balance.
class CollectScreen extends StatefulWidget {
  final String customerId;
  const CollectScreen({super.key, required this.customerId});

  @override
  State<CollectScreen> createState() => _CollectScreenState();
}

class _CollectScreenState extends State<CollectScreen> {
  final TextEditingController _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final c = store.customer(widget.customerId);
    final amount = parseInt(_amount.text);
    if (amount <= 0) {
      toast(context, 'أدخل المبلغ المستلم.');
      return;
    }
    if (amount > c.balance) {
      toast(context, 'المبلغ أكبر من رصيد الزبون (${iqd(c.balance)}).');
      return;
    }
    final pay = store.collect(c, amount);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('سند قبض'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KV('رقم السند', pay.no),
            KV('الزبون', c.name),
            KV('المبلغ', iqd(pay.amount), strong: true),
            KV('الرصيد بعد التحصيل', iqd(c.balance)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('تم')),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = store.customer(widget.customerId);
    return Scaffold(
      appBar: AppBar(title: Text('تحصيل · ${c.name}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Panel(
            child: KV('الرصيد المستحق', iqd(c.balance),
                strong: true, valueColor: kWarn),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              labelText: 'المبلغ المستلم نقداً',
              suffixText: 'د.ع',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () =>
                setState(() => _amount.text = c.balance.toString()),
            child: const Text('كامل الرصيد'),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          FilledButton(
              onPressed: _save, child: const Text('حفظ وإصدار سند القبض')),
        ],
      ),
    );
  }
}
