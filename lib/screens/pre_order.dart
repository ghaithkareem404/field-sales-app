import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

/// Pre-sales order: taken from the warehouse catalogue, delivered later.
class PreOrderScreen extends StatefulWidget {
  final String customerId;
  const PreOrderScreen({super.key, required this.customerId});

  @override
  State<PreOrderScreen> createState() => _PreOrderScreenState();
}

class _PreOrderScreenState extends State<PreOrderScreen> {
  final Map<String, int> _qty = {};
  String _delivery = 'غداً';

  Future<void> _submit() async {
    final c = store.customer(widget.customerId);
    final k = store.calc(_qty, fromVan: false);
    if (k.isEmpty) {
      toast(context, 'أضف صنفاً واحداً على الأقل.');
      return;
    }
    final order = store.saveOrder(c, k, _delivery);
    final pending = order.status == 'pending';
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(pending ? 'أُرسل الطلب للاعتماد' : 'اعتُمد الطلب'),
        content: Text(pending
            ? 'الطلب ${order.no} يتجاوز حد ائتمان الزبون، فينتظر موافقة أدمن المبيعات.'
            : 'الطلب ${order.no} ضمن الحدود واعتُمد تلقائياً. التسليم: ${order.delivery}.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('حسناً')),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = store.customer(widget.customerId);
    final k = store.calc(_qty, fromVan: false);
    final after = c.balance + k.total;
    final overLimit = c.creditLimit > 0 && after > c.creditLimit && !k.isEmpty;
    final freeLines = k.lines.where((l) => l.free).toList();
    final last = store.lastSync;

    return Scaffold(
      appBar: AppBar(title: Text('طلب مسبق · ${c.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        children: [
          Panel(
            child: Column(
              children: [
                KV('رصيد الزبون', iqd(c.balance)),
                KV('حد الائتمان',
                    c.creditLimit == 0 ? 'نقدي عند التسليم' : iqd(c.creditLimit)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('موعد التسليم',
                        style: TextStyle(fontSize: 14, color: kMuted)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment<String>(
                              value: 'غداً', label: Text('غداً')),
                          ButtonSegment<String>(
                              value: 'بعد غد', label: Text('بعد غد')),
                        ],
                        selected: {_delivery},
                        showSelectedIcon: false,
                        onSelectionChanged: (s) =>
                            setState(() => _delivery = s.first),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final p in store.products)
            ProductQtyRow(
              name: p.name,
              detail:
                  '${iqd(p.price)} · بالمخزن ${store.whStock[p.id] ?? 0}',
              note: store.promosFor(p.id).isEmpty
                  ? null
                  : store.promosFor(p.id).first.name,
              value: _qty[p.id] ?? 0,
              max: 9999,
              onChanged: (v) => setState(() => _qty[p.id] = v),
            ),
          for (final l in freeLines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Notice(
                  'بضاعة مجانية: ${l.qty} × ${store.product(l.productId).name}',
                  warn: false),
            ),
          Text(
              last == null
                  ? 'رصيد المخزن حسب البيانات التجريبية.'
                  : 'رصيد المخزن حسب آخر مزامنة ${hm(last)}.',
              style: const TextStyle(fontSize: 12, color: kMuted)),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          KV('${k.lines.length} سطور · ${k.units} وحدة', iqd(k.subtotal)),
          if (k.promoDiscount > 0) KV('خصم العروض', '- ${iqd(k.promoDiscount)}'),
          KV('الإجمالي', iqd(k.total), strong: true),
          if (overLimit) ...[
            const SizedBox(height: 6),
            Notice(
                'الرصيد بعد الطلب ${iqd(after)} ويتجاوز حد الائتمان، فيذهب الطلب لموافقة أدمن المبيعات.'),
          ],
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _submit,
            child: Text(overLimit ? 'إرسال الطلب للاعتماد' : 'إرسال الطلب'),
          ),
        ],
      ),
    );
  }
}
