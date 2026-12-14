import 'package:flutter/material.dart';

import '../store.dart';
import '../ui.dart';

/// The rep checks the approved load line by line before leaving the warehouse.
class LoadScreen extends StatefulWidget {
  const LoadScreen({super.key});

  @override
  State<LoadScreen> createState() => _LoadScreenState();
}

class _LoadScreenState extends State<LoadScreen> {
  final Map<String, int> _received = {};

  @override
  void initState() {
    super.initState();
    final order = store.loadOrder;
    if (order != null && order.isReady) _received.addAll(order.approved);
  }

  void _confirm() {
    store.confirmLoad(_received);
    toast(context, 'أُضيفت الحمولة إلى مخزون السيارة.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final order = store.loadOrder;
    if (order == null || !order.isReady) {
      return Scaffold(
        appBar: AppBar(title: const Text('استلام الحمولة')),
        body: const Center(
          child: Text('لا توجد حمولة جاهزة للاستلام.',
              style: TextStyle(color: kMuted)),
        ),
      );
    }
    var diffs = 0;
    for (final e in order.approved.entries) {
      if ((_received[e.key] ?? 0) != e.value) diffs++;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('استلام الحمولة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('أمر تحميل ${order.no}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const Pill('جهّزها المخزن', bg: kCreamBg, fg: kPrimaryDark),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                    'سيارة ${store.vanCode} · طابق الكميات قبل الخروج من المخزن',
                    style: const TextStyle(fontSize: 13, color: kMuted)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final e in order.approved.entries)
            ProductQtyRow(
              name: store.product(e.key).name,
              detail: 'المجهَّز: ${e.value} ${store.product(e.key).uom}',
              note: (_received[e.key] ?? 0) == e.value
                  ? null
                  : 'فرق: ${(_received[e.key] ?? 0) - e.value}',
              value: _received[e.key] ?? 0,
              max: e.value,
              onChanged: (v) => setState(() => _received[e.key] = v),
            ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          KV('${order.approved.length} أصناف',
              diffs == 0 ? 'كلها مطابقة' : '$diffs فيها فرق',
              valueColor: diffs == 0 ? kPrimaryDark : kWarn),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _confirm,
            child: Text(diffs == 0
                ? 'تأكيد الاستلام'
                : 'تأكيد الاستلام وتسجيل الفرق'),
          ),
        ],
      ),
    );
  }
}
